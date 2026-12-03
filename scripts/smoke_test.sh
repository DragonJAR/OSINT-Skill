#!/usr/bin/env bash
# smoke_test.sh — behavioral smoke tests for the OSINT skill
# Portable: bash 3.2+, BSD/GNU. Exit 0 = all pass, 1 = failures.
set -u
export LC_ALL=C
DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
PASS=0; FAIL=0
ok()  { echo "[PASS] $*"; PASS=$((PASS+1)); }
bad() { echo "[FAIL] $*"; FAIL=$((FAIL+1)); }

# T1 — static integrity: lint.sh exits clean
if bash "$DIR/scripts/lint.sh" "$DIR" >/dev/null 2>&1; then
  ok "T1 lint.sh exits clean"
else
  bad "T1 lint.sh reported findings (run: bash scripts/lint.sh)"
fi

# T2 — secret_scan.py detects canaries (AWS / GitHub PAT / private key)
SC="$DIR/scripts/secret_scan.py"
CANARY="AKIAIOSFODNN7EXAMPLE ghp_$(printf 'a%.0s' $(seq 1 36)) -----BEGIN RSA PRIVATE KEY-----"
HITS=$(printf '%s\n' "$CANARY" > /tmp/osint-smoke-canary.txt && python3 "$SC" /tmp/osint-smoke-canary.txt 2>/dev/null | wc -l | tr -d ' ')
rm -f /tmp/osint-smoke-canary.txt
if [ "${HITS:-0}" -ge 3 ]; then ok "T2 scanner found $HITS/3 canaries"; else bad "T2 scanner found ${HITS:-0}/3 canaries"; fi

# T3 — clean input yields zero findings (no false positives on plain text)
CLEAN=$(printf 'the quick brown fox 221B Baker Street\n' > /tmp/osint-smoke-clean.txt && python3 "$SC" /tmp/osint-smoke-clean.txt 2>/dev/null | wc -l | tr -d ' ')
rm -f /tmp/osint-smoke-clean.txt
if [ "${CLEAN:-1}" -eq 0 ]; then ok "T3 scanner silent on clean text"; else bad "T3 scanner false-positived ($CLEAN hits)"; fi

# T4 — catalog header count matches actual tagged entries (regression guard)
HDR=$(head -1 "$DIR/references/regex-catalog.md" | grep -oE '[0-9]+' | head -1)
ACT=$(grep -cE '^### .*\((CRITICAL|HIGH|MEDIUM|LOW)\)' "$DIR/references/regex-catalog.md")
if [ -n "$HDR" ] && [ "$HDR" = "$ACT" ]; then ok "T4 catalog header ($HDR) == tagged entries"; else bad "T4 catalog header says $HDR, file has $ACT tagged entries"; fi

# T5 — README reference-file claim matches reality
CLAIM=$(grep -oE '[0-9]+ reference files' "$DIR/README.md" | grep -oE '^[0-9]+' | head -1)
REAL=$(find "$DIR/references" -name '*.md' | wc -l | tr -d ' ')
if [ -n "$CLAIM" ] && [ "$CLAIM" = "$REAL" ]; then ok "T5 README claims $CLAIM refs == $REAL on disk"; else bad "T5 README claims '${CLAIM:-none}' refs, disk has $REAL"; fi

# T6 — SKILL.md word budget
W=$(wc -w < "$DIR/SKILL.md" | tr -d ' ')
if [ "$W" -le 5000 ]; then ok "T6 SKILL.md $W words <= 5000"; else bad "T6 SKILL.md $W words > 5000"; fi

# T7 — description length within frontmatter cap (1024 chars)
DESC=$(awk '/^description:/{flag=1} flag && /^[a-z_]+:/ && !/^description:/{flag=0} flag' "$DIR/SKILL.md" | head -1 | sed 's/^description: *//;s/^"//;s/"$//' | wc -c | tr -d ' ')
if [ "${DESC:-9999}" -le 1024 ]; then ok "T7 description ${DESC} chars <= 1024"; else bad "T7 description ${DESC} chars > 1024"; fi

# T8 — all referenced files in references/*.md mentions exist
MISSING=0
for f in SKILL.md references/*.md; do
  grep -oE 'references/[A-Za-z0-9._-]+\.md|scripts/[A-Za-z0-9._-]+\.(sh|py)' "$f" 2>/dev/null | sort -u | while read -r ref; do
    [ -f "$DIR/$ref" ] || echo "MISSING:$ref (from $f)"
  done
done | tee /tmp/osint-smoke-missing.txt | grep -q . && MISSING=1 || MISSING=0
if [ "$MISSING" -eq 0 ]; then ok "T8 all file references exist"; else bad "T8 missing files (see above)"; rm -f /tmp/osint-smoke-missing.txt; fi
rm -f /tmp/osint-smoke-missing.txt

# T9 — source probe classifies transport failures without trusting the network
PROBE_TMP=$(mktemp -d)
trap 'rm -rf "$PROBE_TMP"' EXIT
cat > "$PROBE_TMP/curl" <<'EOF'
#!/usr/bin/env bash
printf '200'
EOF
chmod +x "$PROBE_TMP/curl"
if PATH="$PROBE_TMP:$PATH" bash "$DIR/scripts/check_sources.sh" --url https://example.invalid >/dev/null 2>&1; then
  ok "T9 source probe accepts reachable endpoints"
else
  bad "T9 source probe rejected a reachable endpoint"
fi
if PATH="$PROBE_TMP:$PATH" bash "$DIR/scripts/check_sources.sh" >/dev/null 2>&1 && \
   PATH="$PROBE_TMP:$PATH" bash "$DIR/scripts/check_sources.sh" --relays >/dev/null 2>&1; then
  ok "T9 source probe supports default and relay modes"
else
  bad "T9 source probe failed in default or relay mode"
fi
cat > "$PROBE_TMP/curl" <<'EOF'
#!/usr/bin/env bash
printf '000'
EOF
PATH="$PROBE_TMP:$PATH" bash "$DIR/scripts/check_sources.sh" --url https://example.invalid >/dev/null 2>&1
PROBE_RC=$?
if [ "$PROBE_RC" -eq 2 ]; then ok "T9 source probe fails on unreachable endpoints"; else bad "T9 unreachable probe exit=$PROBE_RC (expected 2)"; fi
cat > "$PROBE_TMP/curl" <<'EOF'
#!/usr/bin/env bash
printf '404'
EOF
PATH="$PROBE_TMP:$PATH" bash "$DIR/scripts/check_sources.sh" --url https://example.invalid >/dev/null 2>&1
PROBE_RC=$?
if [ "$PROBE_RC" -eq 1 ]; then ok "T9 source probe fails on dead endpoints"; else bad "T9 dead probe exit=$PROBE_RC (expected 1)"; fi
if bash "$DIR/scripts/check_sources.sh" --timeout >/dev/null 2>&1; then
  bad "T9 source probe accepts a missing option value"
else
  PROBE_RC=$?
  [ "$PROBE_RC" -eq 2 ] && ok "T9 source probe rejects invalid usage" || bad "T9 invalid usage exit=$PROBE_RC (expected 2)"
fi

# T10 — strict package uses an allowlist and keeps caller-relative output paths
PACKAGE_FIXTURE="$PROBE_TMP/package-fixture"
mkdir -p "$PACKAGE_FIXTURE/scripts" "$PACKAGE_FIXTURE/references"
cp "$DIR/scripts/package_strict.sh" "$PACKAGE_FIXTURE/scripts/"
printf '%s\n' '---' 'name: fixture-skill' '---' > "$PACKAGE_FIXTURE/SKILL.md"
printf '%s\n' 'fixture' > "$PACKAGE_FIXTURE/LICENSE"
printf '%s\n' 'fixture' > "$PACKAGE_FIXTURE/references/example.md"
printf '%s\n' 'local only' > "$PACKAGE_FIXTURE/.env.local"
mkdir -p "$PACKAGE_FIXTURE/.atl"
printf '%s\n' 'local only' > "$PACKAGE_FIXTURE/.atl/private.txt"
if (cd "$PACKAGE_FIXTURE" && bash scripts/package_strict.sh relative.zip >/dev/null 2>&1) && [ -f "$PACKAGE_FIXTURE/relative.zip" ]; then
  if command -v zipinfo >/dev/null 2>&1 && ZIP_LIST=$(zipinfo -1 "$PACKAGE_FIXTURE/relative.zip") && \
     ! printf '%s\n' "$ZIP_LIST" | grep -Eq '(^|/)(\.atl|\.env|README)(/|\.|$)'; then
    ok "T10 strict package excludes local secrets and preserves relative output"
  else
    bad "T10 strict package includes forbidden local files or could not be inspected"
  fi
else
  bad "T10 strict packaging failed or wrote relative output inside staging"
fi
if bash "$DIR/scripts/package_strict.sh" "$PROBE_TMP/skill.zip" >/dev/null 2>&1 && [ -f "$PROBE_TMP/skill.zip" ]; then
  if command -v zipinfo >/dev/null 2>&1 && ZIP_LIST=$(zipinfo -1 "$PROBE_TMP/skill.zip") && \
     printf '%s\n' "$ZIP_LIST" | grep -q '^osint-skill/SKILL.md$' && \
     ! printf '%s\n' "$ZIP_LIST" | grep -Eq '(^|/)(\.atl|\.git|\.idea|\.vscode)(/|$)|(^|/)README(\.[^/]*)?$'; then
    ok "T10 strict package contains the skill without local metadata or README files"
  else
    bad "T10 strict package is incomplete, includes forbidden files, or could not be inspected"
  fi
else
  bad "T10 strict packaging failed"
fi
if grep -qE '^\.atl/?$' "$DIR/.gitignore"; then
  ok "T10 local metadata is ignored"
else
  bad "T10 local metadata exclusion is missing"
fi

echo "──────── smoke: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] || exit 1
