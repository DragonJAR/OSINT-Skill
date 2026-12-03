#!/usr/bin/env bash
# smoke_test.sh — behavioral smoke tests for the OSINT skill
# Portable: bash 3.2+, BSD/GNU. Exit 0 = all pass, 1 = failures.
set -u
export LC_ALL=C
if [ "$#" -gt 1 ]; then
  echo "Usage: $0 [skill-directory]" >&2
  exit 2
fi
DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
PYTHON_BIN=$(command -v python3) || { echo "ERROR: python3 is required" >&2; exit 2; }
export PYTHON_BIN
SMOKE_TMP=$(mktemp -d "${TMPDIR:-/tmp}/osint-smoke.XXXXXX") || exit 2
trap 'rm -rf "$SMOKE_TMP"' EXIT
PASS=0; FAIL=0
ok()  { echo "[PASS] $*"; PASS=$((PASS+1)); }
bad() { echo "[FAIL] $*"; FAIL=$((FAIL+1)); }
expect_rc() {
  local expected="$1" label="$2"; shift 2
  "$@" >"$SMOKE_TMP/command.out" 2>"$SMOKE_TMP/command.err"
  local actual=$?
  [ "$actual" -eq "$expected" ] && ok "$label" || bad "$label (exit $actual, expected $expected)"
}

# T1 — static integrity: lint.sh exits clean
if /bin/bash "$DIR/scripts/lint.sh" "$DIR" >"$SMOKE_TMP/lint.out" 2>&1; then
  ok "T1 lint.sh exits clean"
else
  bad "T1 lint.sh reported findings (run: bash scripts/lint.sh)"
fi
FIND_PROBE="$SMOKE_TMP/find-probe"
mkdir -p "$FIND_PROBE"
cat > "$FIND_PROBE/find" <<'EOF'
#!/bin/sh
echo "simulated find failure" >&2
exit 1
EOF
chmod +x "$FIND_PROBE/find"
PATH="$FIND_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-find-failure.out" 2>&1
FIND_RC=$?
if [ "$FIND_RC" -eq 2 ] && grep -q 'could not enumerate references' "$SMOKE_TMP/lint-find-failure.out"; then
  ok "T1 lint fails closed when reference enumeration fails"
else
  bad "T1 lint accepted incomplete reference enumeration (exit $FIND_RC)"
fi
AWK_PROBE="$SMOKE_TMP/awk-probe"
mkdir -p "$AWK_PROBE"
cat > "$AWK_PROBE/awk" <<'EOF'
#!/bin/sh
echo "simulated awk failure" >&2
exit 1
EOF
chmod +x "$AWK_PROBE/awk"
PATH="$AWK_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-awk-failure.out" 2>&1
AWK_RC=$?
if [ "$AWK_RC" -eq 2 ] && grep -q 'could not parse frontmatter delimiters' "$SMOKE_TMP/lint-awk-failure.out"; then
  ok "T1 lint fails closed when a mandatory parser fails"
else
  bad "T1 lint accepted incomplete parser output (exit $AWK_RC)"
fi
PYTHON_PROBE="$SMOKE_TMP/python-probe"
mkdir -p "$PYTHON_PROBE"
cat > "$PYTHON_PROBE/python3" <<'EOF'
#!/bin/sh
case "$1" in
  */check_links.py)
    if [ "${LINK_PROBE_MODE:-exit2}" = "exception" ]; then
      echo "simulated Python exception" >&2
      exit 1
    fi
    echo "simulated link checker failure" >&2
    exit 2
    ;;
esac
exec "$PYTHON_BIN" "$@"
EOF
chmod +x "$PYTHON_PROBE/python3"
PATH="$PYTHON_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-python-failure.out" 2>&1
PYTHON_RC=$?
if [ "$PYTHON_RC" -eq 2 ] && grep -q 'Markdown link checker failed' "$SMOKE_TMP/lint-python-failure.out" && ! grep -q '^\[HIGH\]' "$SMOKE_TMP/lint-python-failure.out"; then
  ok "T1 lint treats link checker failures as errors"
else
  bad "T1 lint misclassified a failed link checker (exit $PYTHON_RC)"
fi
LINK_PROBE_MODE=exception PATH="$PYTHON_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-python-exception.out" 2>&1
PYTHON_EXCEPTION_RC=$?
if [ "$PYTHON_EXCEPTION_RC" -eq 2 ] && grep -q 'Markdown link checker failed (exit 1)' "$SMOKE_TMP/lint-python-exception.out" && ! grep -q '^\[HIGH\]' "$SMOKE_TMP/lint-python-exception.out"; then
  ok "T1 lint treats Python checker exceptions as errors"
else
  bad "T1 lint misclassified a Python checker exception (exit $PYTHON_EXCEPTION_RC)"
fi
cat > "$PYTHON_PROBE/python3" <<'EOF'
#!/bin/sh
case "$1" in
  */check_links.py) exit 1 ;;
esac
exec "$PYTHON_BIN" "$@"
EOF
PATH="$PYTHON_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-python-empty.out" 2>&1
PYTHON_EMPTY_RC=$?
if [ "$PYTHON_EMPTY_RC" -eq 2 ] && grep -q 'Markdown link checker failed (exit 1)' "$SMOKE_TMP/lint-python-empty.out"; then
  ok "T1 lint rejects empty checker failures"
else
  bad "T1 lint accepted an empty checker failure (exit $PYTHON_EMPTY_RC)"
fi
cat > "$PYTHON_PROBE/python3" <<'EOF'
#!/bin/sh
case "$1" in
  -)
    echo "simulated range expansion failure" >&2
    exit 1
    ;;
esac
exec "$PYTHON_BIN" "$@"
EOF
PATH="$PYTHON_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-range-failure.out" 2>&1
RANGE_HELPER_RC=$?
if [ "$RANGE_HELPER_RC" -eq 2 ] && grep -q 'could not expand cross-reference range' "$SMOKE_TMP/lint-range-failure.out"; then
  ok "T1 lint fails closed when range expansion fails"
else
  bad "T1 lint misclassified a range expansion failure (exit $RANGE_HELPER_RC)"
fi
cat > "$PYTHON_PROBE/python3" <<'EOF'
#!/bin/sh
case "$1" in
  */check_language.py)
    echo 'Traceback (most recent call last):' >&2
    echo 'RuntimeError: simulated parser failure' >&2
    exit 1
    ;;
esac
exec "$PYTHON_BIN" "$@"
EOF
chmod +x "$PYTHON_PROBE/python3"
PATH="$PYTHON_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-policy-exception.out" 2>&1
POLICY_EXCEPTION_RC=$?
if [ "$POLICY_EXCEPTION_RC" -eq 2 ] && grep -q 'language or route checker failed (exit 1)' "$SMOKE_TMP/lint-policy-exception.out" && ! grep -q '^\[HIGH\]' "$SMOKE_TMP/lint-policy-exception.out"; then
  ok "T1 lint treats policy-checker exceptions as errors"
else
  bad "T1 lint misclassified a policy-checker exception (exit $POLICY_EXCEPTION_RC)"
fi
rm -f "$PYTHON_PROBE/python3"
SORT_PROBE="$SMOKE_TMP/sort-probe"
mkdir -p "$SORT_PROBE"
cat > "$SORT_PROBE/sort" <<'EOF'
#!/bin/sh
if [ "$#" -eq 2 ] && [ -f "$2" ]; then
  echo "simulated single-file sort failure" >&2
  exit 1
fi
exec /usr/bin/sort "$@"
EOF
chmod +x "$SORT_PROBE/sort"
PATH="$SORT_PROBE:$PATH" /bin/bash "$DIR/scripts/lint.sh" "$DIR" > "$SMOKE_TMP/lint-sort-failure.out" 2>&1
SORT_RC=$?
if [ "$SORT_RC" -eq 2 ]; then
  ok "T1 lint fails closed when duplicate-heading sorting fails"
else
  bad "T1 lint accepted failed duplicate-heading sorting (exit $SORT_RC)"
fi
expect_rc 2 "T1 lint.sh rejects extra arguments" /bin/bash "$DIR/scripts/lint.sh" "$DIR" extra
if (cd "$DIR" && /bin/bash scripts/lint.sh . >"$SMOKE_TMP/lint-relative.out" 2>&1); then
  ok "T1 lint.sh resolves relative roots and ../scripts links"
else
  bad "T1 lint.sh mishandles a relative skill directory"
fi

# T2 — scanner emits structured, redacted findings
SC="$DIR/scripts/secret_scan.py"
AWS_CANARY='AKIAIOSFODNN7EXAMPLE'
GH_CANARY="ghp_$(printf 'a%.0s' $(seq 1 36))"
KEY_CANARY='-----BEGIN RSA PRIVATE KEY-----'
CANARY="$AWS_CANARY $GH_CANARY $KEY_CANARY"
printf '%s\n' "$CANARY" > "$SMOKE_TMP/canary.txt"
python3 "$SC" "$SMOKE_TMP/canary.txt" > "$SMOKE_TMP/scan.jsonl" 2> "$SMOKE_TMP/scan.err"
SCAN_RC=$?
HITS=$(wc -l < "$SMOKE_TMP/scan.jsonl" | tr -d ' ')
AWS_HITS=$(grep -c '"pattern": "AWS_ACCESS_KEY"' "$SMOKE_TMP/scan.jsonl" || true)
GH_HITS=$(grep -c '"pattern": "GH_PAT_CLASSIC"' "$SMOKE_TMP/scan.jsonl" || true)
KEY_HITS=$(grep -c '"pattern": "RSA_PRIVKEY"' "$SMOKE_TMP/scan.jsonl" || true)
if [ "$SCAN_RC" -eq 0 ] && [ "$AWS_HITS" -ge 1 ] && [ "$GH_HITS" -ge 1 ] && [ "$KEY_HITS" -ge 1 ]; then
  ok "T2 scanner found all 3 canary types (AWS/GitHub/private key; $HITS total hits)"
else
  bad "T2 scanner missed a canary type (AWS=$AWS_HITS GitHub=$GH_HITS private-key=$KEY_HITS; exit $SCAN_RC)"
fi
if grep -qF -e "$AWS_CANARY" -e "$GH_CANARY" -e "$KEY_CANARY" -e "$CANARY" "$SMOKE_TMP/scan.jsonl"; then
  bad "T2 scanner output leaks a secret"
else
  ok "T2 scanner output contains no raw secret"
fi
if python3 - "$SMOKE_TMP/scan.jsonl" <<'PY'
import hashlib, json, sys
value = "AKIAIOSFODNN7EXAMPLE"
rows = [json.loads(line) for line in open(sys.argv[1])]
row = next((r for r in rows if r["pattern"] == "AWS_ACCESS_KEY"), {})
required = {"pattern", "severity", "category", "source", "line", "match_sha256", "match_redacted"}
raise SystemExit(0 if required <= set(row) and row["match_sha256"] == hashlib.sha256(value.encode()).hexdigest() and value not in row["match_redacted"] else 1)
PY
then ok "T2 scanner reports SHA-256 and redacted match"; else bad "T2 scanner JSON contract is incomplete"; fi
printf 'the quick brown fox 221B Baker Street\n' > "$SMOKE_TMP/clean.txt"
python3 "$SC" "$SMOKE_TMP/clean.txt" > "$SMOKE_TMP/clean.jsonl" 2> "$SMOKE_TMP/clean.err"
CLEAN_RC=$?
CLEAN=$(wc -l < "$SMOKE_TMP/clean.jsonl" | tr -d ' ')
if [ "$CLEAN_RC" -eq 0 ] && [ "$CLEAN" -eq 0 ]; then ok "T3 scanner silent on clean text"; else bad "T3 scanner clean-text exit=$CLEAN_RC hits=$CLEAN"; fi
printf '%s\n' "$AWS_CANARY" | python3 "$SC" > "$SMOKE_TMP/stdin.jsonl" 2> "$SMOKE_TMP/stdin.err"
STDIN_RC=$?
if [ "$STDIN_RC" -eq 0 ] && grep -q '"pattern": "AWS_ACCESS_KEY"' "$SMOKE_TMP/stdin.jsonl" && ! grep -qF "$AWS_CANARY" "$SMOKE_TMP/stdin.jsonl"; then
  ok "T3 scanner reads stdin and redacts the finding"
else
  bad "T3 scanner stdin contract failed (exit $STDIN_RC)"
fi
mkdir "$SMOKE_TMP/empty-dir"
expect_rc 0 "T3 scanner accepts an empty directory with zero findings" python3 "$SC" "$SMOKE_TMP/empty-dir"
expect_rc 0 "T3 scanner help exits successfully" python3 "$SC" --help

# T3b — oversized and inaccessible inputs cannot produce a false green
python3 - "$SMOKE_TMP/large.bin" <<'PY'
import sys
with open(sys.argv[1], "wb") as fh:
    fh.truncate(10 * 1024 * 1024 + 1)
PY
expect_rc 3 "T3 scanner exits 3 on incomplete coverage (>10 MB)" python3 "$SC" "$SMOKE_TMP/large.bin"
mkdir "$SMOKE_TMP/link-input"
printf 'clean\n' > "$SMOKE_TMP/outside.txt"
ln -s "$SMOKE_TMP/outside.txt" "$SMOKE_TMP/link-input/secret-link"
expect_rc 3 "T3 scanner reports skipped symlink coverage" python3 "$SC" "$SMOKE_TMP/link-input"
mkdir -p "$SMOKE_TMP/skip-input/node_modules/pkg"
printf '%s\n' 'AKIAIOSFODNN7EXAMPLE' > "$SMOKE_TMP/skip-input/node_modules/pkg/leak.js"
expect_rc 3 "T3 scanner reports excluded directory coverage" python3 "$SC" "$SMOKE_TMP/skip-input"
grep -q 'coverage incomplete' "$SMOKE_TMP/command.err" && grep -q 'node_modules' "$SMOKE_TMP/command.err" && \
  ok "T3 excluded directory warning identifies incomplete coverage" || \
  bad "T3 excluded directory produced no coverage warning"
mkdir -p "$SMOKE_TMP/skip-root/node_modules/pkg"
printf '%s\n' 'AKIAIOSFODNN7EXAMPLE' > "$SMOKE_TMP/skip-root/node_modules/pkg/leak.js"
expect_rc 3 "T3 scanner reports an excluded directory passed as the scan root" python3 "$SC" "$SMOKE_TMP/skip-root/node_modules"
if [ ! -s "$SMOKE_TMP/command.out" ] && grep -q 'coverage incomplete' "$SMOKE_TMP/command.err" && grep -q 'node_modules' "$SMOKE_TMP/command.err"; then
  ok "T3 excluded scan root emits no findings and warns about incomplete coverage"
else
  bad "T3 excluded scan root leaked findings or omitted the coverage warning"
fi
expect_rc 2 "T3 scanner rejects nonexistent path" python3 "$SC" "$SMOKE_TMP/missing"
expect_rc 2 "T3 scanner rejects unknown option" python3 "$SC" --bad

# T3c — catalog regexes retain multiline whitespace semantics
MULTILINE_KEY=$(python3 -c 'print("A" * 40)')
printf 'aws_secret_access_key =\n%s\n' "$MULTILINE_KEY" | python3 "$SC" > "$SMOKE_TMP/multiline.jsonl" 2> "$SMOKE_TMP/multiline.err"
MULTILINE_RC=$?
if [ "$MULTILINE_RC" -eq 0 ] && grep -q '"pattern": "AWS_SECRET_TYPED"' "$SMOKE_TMP/multiline.jsonl"; then
  ok "T3c scanner detects a multiline typed AWS secret"
else
  bad "T3c scanner missed a multiline typed AWS secret (exit $MULTILINE_RC)"
fi
if grep -qF "$MULTILINE_KEY" "$SMOKE_TMP/multiline.jsonl"; then
  bad "T3c multiline scanner output leaks the secret"
else
  ok "T3c multiline scanner output remains redacted"
fi
expect_rc 0 "T3 scanner self-test passes" python3 "$SC" --self-test
if PYTHONOPTIMIZE=1 python3 "$SC" --self-test >"$SMOKE_TMP/scanner-opt.out" 2>&1; then
  ok "T3 scanner regressions remain active under PYTHONOPTIMIZE=1"
else
  bad "T3 scanner self-test was weakened by optimized Python"
fi

# T4 — catalog header count matches actual tagged entries (regression guard)
HDR=$(head -1 "$DIR/references/regex-catalog.md" | grep -oE '[0-9]+ tagged secret patterns' | grep -oE '^[0-9]+')
ACT=$(grep -cE '^### .*\((CRITICAL|HIGH|MEDIUM|LOW)\)' "$DIR/references/regex-catalog.md")
if [ -n "$HDR" ] && [ "$HDR" = "$ACT" ]; then ok "T4 catalog header ($HDR) == tagged entries"; else bad "T4 catalog header says ${HDR:-none}, file has $ACT tagged entries"; fi

# T5 — README reference-file claim matches reality
CLAIM=$(grep -oE '[0-9]+ reference files' "$DIR/README.md" | grep -oE '^[0-9]+' | head -1)
REAL=$(find "$DIR/references" -name '*.md' | wc -l | tr -d ' ')
if [ -n "$CLAIM" ] && [ "$CLAIM" = "$REAL" ]; then ok "T5 README claims $CLAIM refs == $REAL on disk"; else bad "T5 README claims '${CLAIM:-none}' refs, disk has $REAL"; fi

# T6 — SKILL.md word budget
W=$(wc -w < "$DIR/SKILL.md" | tr -d ' ')
if [ "$W" -le 5000 ]; then ok "T6 SKILL.md $W words <= 5000"; else bad "T6 SKILL.md $W words > 5000"; fi
if python3 - "$DIR/references/people-investigation.md" <<'PY'
import re
import sys

text = open(sys.argv[1], encoding="utf-8").read()
expected = {
    "Quick": (1, 10, 8, 2),
    "Standard": (1, 25, 18, 7),
    "Deep": (26, 50, 17, 8),
}
errors = []
for depth, (first, last, searches, scrapes) in expected.items():
    match = re.search(
        rf"#### §40\.6\.\d+ Person Investigation — {depth}.*?```queryplan\n(.*?)```",
        text,
        re.S,
    )
    if not match:
        errors.append(f"{depth}: missing queryplan")
        continue
    calls = re.findall(r"^\s*Q(\d+):\s*(web_search|web_scrape)\(", match.group(1), re.M)
    numbers = [int(number) for number, _ in calls]
    actual = (
        sum(kind == "web_search" for _, kind in calls),
        sum(kind == "web_scrape" for _, kind in calls),
    )
    if numbers != list(range(first, last + 1)) or actual != (searches, scrapes):
        errors.append(f"{depth}: got {actual}, Q{numbers[:1]}..Q{numbers[-1:]}")

native = text.split("## Native-Only Capability Substitutions", 1)
if len(native) != 2:
    errors.append("native-only capability substitutions are missing")
else:
    native_text = native[1].split("## ", 1)[0]
    for heading in ("§40.6.1", "§40.6.2", "§40.6.3", "§40.5", "§41"):
        if heading not in native_text:
            errors.append(f"native-only substitutions must route to {heading}")
    if "STEP 1" in native_text or "QUICK PERSON INVESTIGATION" in native_text:
        errors.append("native-only duplicate query playbook must not exist")
if errors:
    print("\n".join(errors), file=sys.stderr)
    raise SystemExit(1)
print("Quick 8+2; Standard 18+7; Deep extension 17+8 (35+15 total)")
PY
then ok "T6b person query plans match Quick/Standard/Deep budgets"; else bad "T6b person query-plan budget or sequence drift"; fi

# T7 — description length within frontmatter cap (1024 Unicode code points)
DESC=$(python3 "$DIR/scripts/frontmatter.py" "$DIR/SKILL.md")
if [ -n "${DESC:-}" ] && [ "$DESC" -le 1024 ]; then ok "T7 description ${DESC} chars <= 1024"; else bad "T7 description ${DESC:-missing} violates the 1024-char cap"; fi
python3 - "$DIR/scripts/frontmatter.py" "$SMOKE_TMP/unicode-skill.md" <<'PY'
import importlib.util
import json
from pathlib import Path
import sys

spec = importlib.util.spec_from_file_location("frontmatter", sys.argv[1])
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
value = "Use when " + "é" * 600 + ' "quoted"'
path = Path(sys.argv[2])
path.write_text('---\nname: unicode-fixture\ndescription: ' + json.dumps(value, ensure_ascii=False) + '\n---\n', encoding="utf-8")
expected = len(value)
actual = module.description_length(path)
if actual != expected:
    raise SystemExit(f"Unicode description length {actual}, expected {expected}")
PY
if [ "$?" -eq 0 ]; then ok "T7 shared parser counts Unicode and escaped quotes"; else bad "T7 shared parser miscounted description characters"; fi

# T8 — all referenced files in references/*.md mentions exist
MISSING=0
: > "$SMOKE_TMP/missing.txt"
for f in "$DIR/SKILL.md" "$DIR"/references/*.md; do
  grep -oE 'references/[A-Za-z0-9._-]+\.md|scripts/[A-Za-z0-9._-]+\.(sh|py)' "$f" 2>/dev/null | sort -u | while read -r ref; do
    [ -f "$DIR/$ref" ] || echo "MISSING:$ref (from $f)"
  done >> "$SMOKE_TMP/missing.txt"
done
if [ -s "$SMOKE_TMP/missing.txt" ]; then
  MISSING=1
  cat "$SMOKE_TMP/missing.txt"
fi
if [ "$MISSING" -eq 0 ]; then ok "T8 all file references exist"; else bad "T8 missing files (see above)"; fi

# T9 — source probe never trusts output when curl fails
PROBE_TMP="$SMOKE_TMP/probe"
mkdir "$PROBE_TMP"
cat > "$PROBE_TMP/curl" <<'EOF'
#!/bin/sh
printf '200'
exit 7
EOF
chmod +x "$PROBE_TMP/curl"
PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" --url https://example.invalid > "$SMOKE_TMP/probe.out" 2>&1
PROBE_RC=$?
if [ "$PROBE_RC" -eq 2 ] && grep -q '^UNREACHABLE' "$SMOKE_TMP/probe.out" && ! grep -q '^ALIVE' "$SMOKE_TMP/probe.out"; then
  ok "T9 curl exit 7 with status 200 is UNREACHABLE"
else
  bad "T9 curl transport failure was misclassified (exit $PROBE_RC)"
fi
cat > "$PROBE_TMP/curl" <<'EOF'
#!/bin/sh
printf '200'
exit 0
EOF
PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" --url https://example.invalid > "$SMOKE_TMP/probe-alive.out" 2>&1
PROBE_ALIVE_RC=$?
if [ "$PROBE_ALIVE_RC" -eq 0 ] && grep -q '^ALIVE  *200' "$SMOKE_TMP/probe-alive.out"; then
  ok "T9 successful status 200 is classified ALIVE"
else
  bad "T9 successful status 200 was rejected or misclassified (exit $PROBE_ALIVE_RC)"
fi
cat > "$PROBE_TMP/curl" <<'EOF'
#!/bin/sh
printf '%s' "${FAKE_STATUS:-200}"
exit "${FAKE_RC:-0}"
EOF
chmod +x "$PROBE_TMP/curl"
probe_case() {
  local status="$1" curl_rc="$2" expected_class="$3" expected_rc="$4"
  FAKE_STATUS="$status" FAKE_RC="$curl_rc" PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" --url https://example.invalid > "$SMOKE_TMP/probe-case.out" 2>&1
  local actual=$?
  if [ "$actual" -eq "$expected_rc" ] && grep -q "^$expected_class  *$status" "$SMOKE_TMP/probe-case.out"; then
    ok "T9 classifies status $status / curl $curl_rc as $expected_class (exit $actual)"
  else
    bad "T9 misclassified status $status / curl $curl_rc (exit $actual, expected $expected_class/$expected_rc)"
  fi
}
probe_case 200 0 ALIVE 0
probe_case 301 0 ALIVE 0
probe_case 403 0 BLOCKED 0
probe_case 429 0 BLOCKED 0
probe_case 503 0 FLAKY 0
probe_case 404 0 DEAD 1
probe_case 400 0 ERROR 2
probe_case 200 28 UNREACHABLE 2
probe_case 404 7 UNREACHABLE 2
cat > "$PROBE_TMP/curl" <<'EOF'
#!/bin/sh
if [ "$#" -eq 0 ]; then exit 2; fi
for arg in "$@"; do url=$arg; done
case "$url" in
  */second) printf '404'; exit 7 ;;
  *) printf '404'; exit 0 ;;
esac
EOF
chmod +x "$PROBE_TMP/curl"
PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" --url https://example.invalid --url https://example.invalid/second > "$SMOKE_TMP/probe-mixed.out" 2>&1
PROBE_MIXED_RC=$?
if [ "$PROBE_MIXED_RC" -eq 1 ] && grep -q '^DEAD  *404' "$SMOKE_TMP/probe-mixed.out" && grep -q '^UNREACHABLE  *404' "$SMOKE_TMP/probe-mixed.out"; then
  ok "T9 DEAD wins over UNREACHABLE in mixed probe results"
else
  bad "T9 mixed-result exit precedence failed (exit $PROBE_MIXED_RC)"
fi
cat > "$PROBE_TMP/curl" <<'EOF'
#!/bin/sh
printf '200'
exit 0
EOF
chmod +x "$PROBE_TMP/curl"
PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" > /dev/null 2>&1 && PATH="$PROBE_TMP:$PATH" /bin/bash "$DIR/scripts/check_sources.sh" --relays > /dev/null 2>&1
[ "$?" -eq 0 ] && ok "T9 source probe supports default and relay modes" || bad "T9 source probe failed in default or relay mode"
expect_rc 2 "T9 source probe rejects invalid URL scheme" /bin/bash "$DIR/scripts/check_sources.sh" --url file:///etc/passwd
expect_rc 2 "T9 source probe rejects empty URL" /bin/bash "$DIR/scripts/check_sources.sh" --url ''
expect_rc 2 "T9 source probe rejects missing option value" /bin/bash "$DIR/scripts/check_sources.sh" --timeout
SOURCE_MISSING="$SMOKE_TMP/source-missing.sh"
sed '/^for tool in/,$d' "$DIR/scripts/check_sources.sh" > "$SOURCE_MISSING"
cat >> "$SOURCE_MISSING" <<'EOF'
probe() { :; }
run_parallel 'https://example.invalid/one' 'https://example.invalid/two'
EOF
expect_rc 2 "T9 source probe rejects missing result files" /bin/bash "$SOURCE_MISSING"
SOURCE_MISMATCH="$SMOKE_TMP/source-mismatch.sh"
sed '/^for tool in/,$d' "$DIR/scripts/check_sources.sh" > "$SOURCE_MISMATCH"
cat >> "$SOURCE_MISMATCH" <<'EOF'
probe() { printf '1\tALIVE\t200\thttps://wrong.invalid\n'; }
run_parallel 'https://example.invalid/one' 'https://example.invalid/two'
EOF
expect_rc 2 "T9 source probe rejects mismatched result identity" /bin/bash "$SOURCE_MISMATCH"
set +e
/bin/bash "$SOURCE_MISSING" > "$SMOKE_TMP/probe-missing.out" 2> "$SMOKE_TMP/probe-missing.err"
SOURCE_MISSING_RC=$?
if [ "$SOURCE_MISSING_RC" -eq 2 ] && grep -q '^ERROR  *000  https://example.invalid/one' "$SMOKE_TMP/probe-missing.out" && grep -q '^ERROR  *000  https://example.invalid/two' "$SMOKE_TMP/probe-missing.out"; then
  ok "T9 missing probe results remain visible as ERROR rows"
else
  bad "T9 missing probe results disappeared from the report (exit $SOURCE_MISSING_RC)"
fi

# T10 — strict package uses an allowlist and preserves the old destination on failure
PACKAGE_FIXTURE="$SMOKE_TMP/package-fixture"
mkdir -p "$PACKAGE_FIXTURE/scripts" "$PACKAGE_FIXTURE/references"
mkdir -p "$PACKAGE_FIXTURE/references/nested" "$PACKAGE_FIXTURE/scripts/nested"
cp "$DIR/scripts/package_strict.sh" "$DIR/scripts/frontmatter.py" "$PACKAGE_FIXTURE/scripts/"
printf '%s\n' 'print(1)' > "$PACKAGE_FIXTURE/scripts/nested/allowed.py"
mkdir -p "$PACKAGE_FIXTURE/scripts/__pycache__"
printf '%s\n' 'transient bytecode' > "$PACKAGE_FIXTURE/scripts/__pycache__/ignored.pyc"
printf '%s\n' '---' 'name: fixture-skill' 'description: "Use when testing strict package validation."' '---' > "$PACKAGE_FIXTURE/SKILL.md"
FIXTURE_PACKAGE_NAME=$(python3 "$DIR/scripts/frontmatter.py" --name "$PACKAGE_FIXTURE/SKILL.md") || exit 2
printf '%s\n' 'fixture' > "$PACKAGE_FIXTURE/LICENSE"
printf '%s\n' 'fixture' > "$PACKAGE_FIXTURE/references/example.md"
printf '%s\n' 'nested fixture' > "$PACKAGE_FIXTURE/references/nested/allowed.md"
printf '%s\n' 'local only' > "$PACKAGE_FIXTURE/.env.local"
mkdir -p "$PACKAGE_FIXTURE/.atl"
printf '%s\n' 'local only' > "$PACKAGE_FIXTURE/.atl/private.txt"
printf '%s\n' 'previous package sentinel' > "$SMOKE_TMP/existing.zip"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package.out" 2>&1); then
  if command -v zipinfo >/dev/null 2>&1 && ZIP_LIST=$(zipinfo -1 "$SMOKE_TMP/existing.zip") && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$FIXTURE_PACKAGE_NAME/SKILL.md" && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$FIXTURE_PACKAGE_NAME/LICENSE" && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$FIXTURE_PACKAGE_NAME/references/nested/allowed.md" && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$FIXTURE_PACKAGE_NAME/scripts/nested/allowed.py" && \
     ! printf '%s\n' "$ZIP_LIST" | grep -q '__pycache__' && \
     ! printf '%s\n' "$ZIP_LIST" | grep -Eq '(^|/)(\.atl|\.env|README)(/|\.|$)'; then
    ok "T10 strict package includes nested allowlisted files and excludes local secrets"
  else
    bad "T10 strict package includes forbidden local files or could not be inspected"
  fi
else
  bad "T10 strict packaging failed"
fi
cp "$SMOKE_TMP/existing.zip" "$SMOKE_TMP/existing.before.zip"
if (cd "$PACKAGE_FIXTURE" && OSINT_PACKAGE_DIR="$SMOKE_TMP/default-package" /bin/bash scripts/package_strict.sh >"$SMOKE_TMP/package-default.out" 2>&1); then
  bad "T10 package created a missing default destination directory"
elif grep -q 'destination directory does not exist' "$SMOKE_TMP/package-default.out"; then
  ok "T10 package validates the no-argument destination directory"
else
  bad "T10 no-argument packaging failed for the wrong reason"
fi
mkdir -p "$SMOKE_TMP/default-package"
if (cd "$PACKAGE_FIXTURE" && OSINT_PACKAGE_DIR="$SMOKE_TMP/default-package" /bin/bash scripts/package_strict.sh >"$SMOKE_TMP/package-default.out" 2>&1) && [ -f "$SMOKE_TMP/default-package/$FIXTURE_PACKAGE_NAME-strict.zip" ] && [ ! -e "$PACKAGE_FIXTURE/$FIXTURE_PACKAGE_NAME-strict.zip" ]; then
  ok "T10 no-argument packaging writes outside the source tree"
else
  bad "T10 no-argument packaging did not honor the default directory"
fi
mv "$PACKAGE_FIXTURE/LICENSE" "$SMOKE_TMP/license-target"
ln -s "$SMOKE_TMP/license-target" "$PACKAGE_FIXTURE/LICENSE"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package-license-link.out" 2>&1); then
  bad "T10 package accepted a LICENSE symlink"
else
  if cmp -s "$SMOKE_TMP/existing.before.zip" "$SMOKE_TMP/existing.zip" && \
     grep -q 'LICENSE' "$SMOKE_TMP/package-license-link.out" && \
     grep -q 'symbolic link' "$SMOKE_TMP/package-license-link.out"; then
    ok "T10 package rejects LICENSE symlink without destroying prior destination"
  else
    bad "T10 LICENSE symlink failure damaged prior destination or gave no clear error"
  fi
fi
rm "$PACKAGE_FIXTURE/LICENSE"
mv "$SMOKE_TMP/license-target" "$PACKAGE_FIXTURE/LICENSE"
printf '%s\n' 'secret fixture' > "$PACKAGE_FIXTURE/references/nested/.env.local"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/nested-env.zip" >"$SMOKE_TMP/package-nested-env.out" 2>&1); then
  bad "T10 package accepted a nested .env.local file"
elif grep -q 'prohibited package file: references/nested/.env.local' "$SMOKE_TMP/package-nested-env.out"; then
  ok "T10 package rejects and identifies the nested prohibited file"
else
  bad "T10 nested prohibited-file failure lacked the exact path"
fi
(cd "$PACKAGE_FIXTURE" && printf '%s\n' 'secret fixture' > references/.env.local && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package-reject.out" 2>&1)
REJECT_RC=$?
if [ "$REJECT_RC" -ne 0 ] && cmp -s "$SMOKE_TMP/existing.before.zip" "$SMOKE_TMP/existing.zip" && grep -q 'prohibited package file: references/.env.local' "$SMOKE_TMP/package-reject.out"; then
  ok "T10 package rejects .env.local without destroying prior destination"
else
  bad "T10 .env.local failure damaged prior destination or gave no clear error"
fi
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$PACKAGE_FIXTURE/references/internal.zip" >"$SMOKE_TMP/package-inside.out" 2>&1); then
  bad "T10 package accepted a destination inside its source tree"
elif grep -q 'destination must be outside' "$SMOKE_TMP/package-inside.out"; then
  ok "T10 package rejects destinations inside the source tree"
else
  bad "T10 inside-source destination failure lacked a clear error (see package-inside.out)"
fi
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP" >"$SMOKE_TMP/package-dir.out" 2>&1); then
  bad "T10 package accepted an existing directory as destination"
elif grep -q 'destination.*directory' "$SMOKE_TMP/package-dir.out"; then
  ok "T10 package rejects an existing directory destination"
else
  bad "T10 directory destination failure lacked a clear error"
fi
rm -f "$PACKAGE_FIXTURE/references/.env.local" "$PACKAGE_FIXTURE/references/nested/.env.local"
printf '%s\n' 'local documentation' > "$PACKAGE_FIXTURE/references/ReadMe.md"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/readme.zip" >"$SMOKE_TMP/package-readme.out" 2>&1); then
  bad "T10 package accepted a mixed-case README"
elif grep -q 'prohibited package file: references/ReadMe.md' "$SMOKE_TMP/package-readme.out"; then
  ok "T10 package rejects README names case-insensitively"
else
  bad "T10 mixed-case README failure lacked the exact path"
fi
rm -f "$PACKAGE_FIXTURE/references/ReadMe.md"
mv "$PACKAGE_FIXTURE/references" "$PACKAGE_FIXTURE/references.target"
ln -s "$PACKAGE_FIXTURE/references.target" "$PACKAGE_FIXTURE/references"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/root-link.zip" >"$SMOKE_TMP/package-root-link.out" 2>&1); then
  bad "T10 package accepted a symlinked references root"
elif grep -q 'required package directory is missing or is a symbolic link: references' "$SMOKE_TMP/package-root-link.out"; then
  ok "T10 package rejects a symlinked references root"
else
  bad "T10 references-root symlink failure lacked a clear error"
fi
rm "$PACKAGE_FIXTURE/references"
mv "$PACKAGE_FIXTURE/references.target" "$PACKAGE_FIXTURE/references"
ZIPINFO_PROBE="$SMOKE_TMP/zipinfo-probe"
mkdir -p "$ZIPINFO_PROBE"
cat > "$ZIPINFO_PROBE/zipinfo" <<'EOF'
#!/bin/sh
i=0
while [ "$#" -gt 0 ]; do
  if [ "$1" = "-1" ]; then i=1; fi
  shift
done
[ "$i" -eq 1 ] || exit 2
i=0
while [ "$i" -lt 50000 ]; do
  printf '%s\n' "$FIXTURE_PACKAGE_NAME/references/file-%05d.md" "$i"
  i=$((i + 1))
done
printf '%s\n' "$FIXTURE_PACKAGE_NAME/.env.local"
EOF
chmod +x "$ZIPINFO_PROBE/zipinfo"
if PYTHON_BIN="$PYTHON_BIN" FIXTURE_PACKAGE_NAME="$FIXTURE_PACKAGE_NAME" PATH="$ZIPINFO_PROBE:$PATH" /bin/bash "$PACKAGE_FIXTURE/scripts/package_strict.sh" "$SMOKE_TMP/zip-pipe.zip" > "$SMOKE_TMP/package-zip-pipe.out" 2>&1; then
  bad "T10 package accepted a late prohibited ZIP entry"
elif grep -q 'package contains local metadata' "$SMOKE_TMP/package-zip-pipe.out" && [ ! -e "$SMOKE_TMP/zip-pipe.zip" ]; then
  ok "T10 package rejects a late prohibited ZIP entry without SIGPIPE false green"
else
  bad "T10 late ZIP-entry failure was missed or misreported"
fi
# Reject special files even when find cannot classify them as regular entries.
mkfifo "$PACKAGE_FIXTURE/references/nested/pipe.md"
if (cd "$PACKAGE_FIXTURE" && /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package-fifo.out" 2>&1); then
  bad "T10 package accepted a FIFO"
elif grep -q 'not a regular file: references/nested/pipe.md' "$SMOKE_TMP/package-fifo.out" && cmp -s "$SMOKE_TMP/existing.before.zip" "$SMOKE_TMP/existing.zip"; then
  ok "T10 package rejects FIFOs without replacing the verified destination"
else
  bad "T10 FIFO rejection was missing or misreported"
fi
rm -f "$PACKAGE_FIXTURE/references/nested/pipe.md"

# Inject an extra member and a same-length content mutation into staged ZIPs.
# The exact manifest must reject both; zipinfo-only checks accept them.
cat > "$SMOKE_TMP/zip-mutator" <<'EOF'
#!/bin/sh
python3 - "$1" "$2" "$ZIP_MODE" <<'PY'
import sys
import zipfile
source, destination, mode = sys.argv[1:]
with zipfile.ZipFile(source) as original, zipfile.ZipFile(destination, "w") as mutated:
    for item in original.infolist():
        data = original.read(item.filename)
        if mode == "content" and item.filename.endswith("/references/example.md"):
            data = b"X" + data[1:]
        mutated.writestr(item, data)
    if mode == "extra":
        mutated.writestr("fixture-skill/references/unexpected.md", "unexpected\n")
PY
EOF
chmod +x "$SMOKE_TMP/zip-mutator"
REAL_ZIP=$(command -v zip)
for ZIP_MODE in extra content; do
  mkdir -p "$SMOKE_TMP/zip-$ZIP_MODE-probe"
  cat > "$SMOKE_TMP/zip-$ZIP_MODE-probe/zip" <<EOF
#!/bin/sh
archive=""
for argument in "\$@"; do
  case "\$argument" in *.zip) archive="\$argument" ;; esac
done
if [ -z "\$archive" ]; then exit 2; fi
if [ -n "\${REAL_ZIP:-}" ]; then
  "\$REAL_ZIP" "\$@" || exit $?
else
  /usr/bin/zip "\$@" || exit $?
fi
mutated="\$archive.mutated"
"\$SMOKE_TMP/zip-mutator" "\$archive" "\$mutated" || exit $?
mv "\$mutated" "\$archive"
EOF
  chmod +x "$SMOKE_TMP/zip-$ZIP_MODE-probe/zip"
  if (cd "$PACKAGE_FIXTURE" && REAL_ZIP="$REAL_ZIP" SMOKE_TMP="$SMOKE_TMP" ZIP_MODE="$ZIP_MODE" PATH="$SMOKE_TMP/zip-$ZIP_MODE-probe:$PATH" /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package-$ZIP_MODE.out" 2>&1); then
    bad "T10 package accepted a $ZIP_MODE ZIP mutation"
  elif grep -Eq 'package entries differ|package content differs' "$SMOKE_TMP/package-$ZIP_MODE.out" && cmp -s "$SMOKE_TMP/existing.before.zip" "$SMOKE_TMP/existing.zip"; then
    ok "T10 package rejects a $ZIP_MODE ZIP mutation without replacing the destination"
  else
    bad "T10 $ZIP_MODE ZIP mutation was missed or misreported"
  fi
done

# Simulate a short/corrupt copy after successful staging and verification.
cat > "$SMOKE_TMP/cp-mutator" <<'EOF'
#!/bin/sh
/bin/cp "$@"
case "$1" in
  */package.zip)
    destination="$2"
    count=$(wc -c < "$destination" | tr -d ' ')
    if [ "$count" -gt 32 ]; then
      printf 'corrupt' | dd of="$destination" bs=1 seek="$((count - 7))" conv=notrunc 2>/dev/null
    fi
    ;;
esac
EOF
chmod +x "$SMOKE_TMP/cp-mutator"
mkdir -p "$SMOKE_TMP/cp-probe"
cat > "$SMOKE_TMP/cp-probe/cp" <<'EOF'
#!/bin/sh
exec "$SMOKE_TMP/cp-mutator" "$@"
EOF
chmod +x "$SMOKE_TMP/cp-probe/cp"
if (cd "$PACKAGE_FIXTURE" && SMOKE_TMP="$SMOKE_TMP" PATH="$SMOKE_TMP/cp-probe:$PATH" /bin/bash scripts/package_strict.sh "$SMOKE_TMP/existing.zip" >"$SMOKE_TMP/package-copy.out" 2>&1); then
  bad "T10 package accepted a corrupt final temporary copy"
elif grep -Eq 'final package copy does not match|could not verify package contents' "$SMOKE_TMP/package-copy.out" && cmp -s "$SMOKE_TMP/existing.before.zip" "$SMOKE_TMP/existing.zip"; then
  ok "T10 package rejects a corrupt final copy before atomic replacement"
else
  bad "T10 corrupt final copy was missed or misreported"
fi
expect_rc 2 "T10 package rejects extra arguments" /bin/bash "$DIR/scripts/package_strict.sh" one two
REAL_PACKAGE_NAME=$(python3 "$DIR/scripts/frontmatter.py" --name "$DIR/SKILL.md")
if /bin/bash "$DIR/scripts/package_strict.sh" "$SMOKE_TMP/skill.zip" >"$SMOKE_TMP/package-real.out" 2>&1 && [ -f "$SMOKE_TMP/skill.zip" ]; then
  if command -v zipinfo >/dev/null 2>&1 && ZIP_LIST=$(zipinfo -1 "$SMOKE_TMP/skill.zip") && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$REAL_PACKAGE_NAME/SKILL.md" && \
     printf '%s\n' "$ZIP_LIST" | grep -qx "$REAL_PACKAGE_NAME/LICENSE" && \
     ! printf '%s\n' "$ZIP_LIST" | grep -Eq '(^|/)(\.atl|\.git|\.idea|\.vscode)(/|$)|(^|/)README(\.[^/]*)?$'; then
    ok "T10 strict package contains the skill without local metadata or README files"
  else
    bad "T10 strict package is incomplete, includes forbidden files, or could not be inspected"
  fi
else
  bad "T10 strict packaging failed"
fi
if grep -qE '^\.atl/?$' "$DIR/.gitignore"; then ok "T10 local metadata is ignored"; else bad "T10 local metadata exclusion is missing"; fi

# T13 — every advertised route must load its real owner and section headings
expect_rc 0 "T13 route checker handles numeric and cross-depth ranges" python3 "$DIR/scripts/check_routes.py" --self-test
if python3 "$DIR/scripts/check_routes.py" "$DIR" > "$SMOKE_TMP/routes.out" 2>&1; then
  ok "T13 all 18 routes load existing owner files and section headings"
else
  bad "T13 found an unreachable route"
  cat "$SMOKE_TMP/routes.out"
fi
ROUTE_FIXTURE="$SMOKE_TMP/route-fixture"
mkdir -p "$ROUTE_FIXTURE"
cp "$DIR/SKILL.md" "$ROUTE_FIXTURE/SKILL.md"
cp -R "$DIR/references" "$ROUTE_FIXTURE/references"
sed '/^| 1 | \*\*Person Investigation\*\*/d' "$DIR/SKILL.md" > "$ROUTE_FIXTURE/SKILL.md"
if PYTHONOPTIMIZE=1 python3 "$DIR/scripts/check_routes.py" "$ROUTE_FIXTURE" > "$SMOKE_TMP/routes-optimized.out" 2>&1; then
  bad "T13 optimized Python hid a missing router row"
else
  ok "T13 rejects a missing router row under PYTHONOPTIMIZE=1"
fi
cp "$DIR/SKILL.md" "$ROUTE_FIXTURE/SKILL.md"
set +e
python3 "$DIR/scripts/check_routes.py" "$ROUTE_FIXTURE" > "$SMOKE_TMP/routes-restored.out" 2> "$SMOKE_TMP/routes-restored.err"
ROUTE_RESTORED_RC=$?
if [ "$ROUTE_RESTORED_RC" -eq 0 ]; then
  ok "T13 route checker accepts the restored router"
else
  bad "T13 route checker rejected the restored router (exit $ROUTE_RESTORED_RC)"
fi
sed '/^| 1 | \*\*Person Investigation\*\*/d' "$DIR/SKILL.md" > "$ROUTE_FIXTURE/SKILL.md"
python3 "$DIR/scripts/check_routes.py" "$ROUTE_FIXTURE" > "$SMOKE_TMP/routes-missing-row.out" 2> "$SMOKE_TMP/routes-missing-row.err"
ROUTE_ROW_RC=$?
if [ "$ROUTE_ROW_RC" -eq 1 ] && grep -q 'router must advertise 18 ordered routes' "$SMOKE_TMP/routes-missing-row.out" && [ ! -s "$SMOKE_TMP/routes-missing-row.err" ]; then
  ok "T13 malformed router content is a stdout finding"
else
  bad "T13 malformed router violated the finding contract (exit $ROUTE_ROW_RC)"
fi
python3 "$DIR/scripts/check_routes.py" "$SMOKE_TMP/absent-route-root" > "$SMOKE_TMP/routes-unreadable.out" 2> "$SMOKE_TMP/routes-unreadable.err"
ROUTE_UNREADABLE_RC=$?
if [ "$ROUTE_UNREADABLE_RC" -eq 2 ] && [ ! -s "$SMOKE_TMP/routes-unreadable.out" ] && [ -s "$SMOKE_TMP/routes-unreadable.err" ]; then
  ok "T13 unreadable route input remains an operational error"
else
  bad "T13 unreadable route input was misclassified (exit $ROUTE_UNREADABLE_RC)"
fi
/bin/bash "$DIR/scripts/lint.sh" "$ROUTE_FIXTURE" > "$SMOKE_TMP/lint-route-row.out" 2>&1
LINT_ROUTE_ROW_RC=$?
if [ "$LINT_ROUTE_ROW_RC" -eq 1 ] && grep -q '^\[HIGH\].*router must advertise 18 ordered routes' "$SMOKE_TMP/lint-route-row.out"; then
  ok "T11 lint reports malformed router content as findings"
else
  bad "T11 lint misclassified malformed router content (exit $LINT_ROUTE_ROW_RC)"
fi
cp "$DIR/SKILL.md" "$ROUTE_FIXTURE/SKILL.md"
sed '/^### §40\.2 /d' "$ROUTE_FIXTURE/references/people-investigation.md" > "$SMOKE_TMP/people-range.md"
mv "$SMOKE_TMP/people-range.md" "$ROUTE_FIXTURE/references/people-investigation.md"
if python3 "$DIR/scripts/check_routes.py" "$ROUTE_FIXTURE" > "$SMOKE_TMP/routes-range.out" 2>&1; then
  bad "T13 accepted a range with a missing intermediate section"
else
  ok "T13 rejects a missing intermediate section inside a route range"
fi
cp "$DIR/references/people-investigation.md" "$ROUTE_FIXTURE/references/people-investigation.md"
sed '/^### Stage 1 /d' "$ROUTE_FIXTURE/references/recon-pipeline.md" > "$SMOKE_TMP/recon-stage.md"
mv "$SMOKE_TMP/recon-stage.md" "$ROUTE_FIXTURE/references/recon-pipeline.md"
if python3 "$DIR/scripts/check_routes.py" "$ROUTE_FIXTURE" > "$SMOKE_TMP/routes-stage.out" 2>&1; then
  bad "T13 accepted a route advertising a missing Stage"
else
  ok "T13 rejects a missing advertised Stage"
fi

# T11 — focused lint regressions in a disposable minimal project
LINT_FIXTURE="$SMOKE_TMP/lint-fixture"
mkdir -p "$LINT_FIXTURE/references" "$LINT_FIXTURE/scripts"
cat > "$LINT_FIXTURE/SKILL.md" <<'EOF'
---
name: lint-fixture
description: "Use when testing lint references."
metadata:
  version: 1.0.0
compatibility: "Bash 3.2+ and Python 3"
license: Apache-2.0
---

# Lint fixture

## §1 Start

See §2 in `references/right.md` and [right](references/right.md).

See §2 in `references/right.md` → §32 continues in the global namespace.

`references/right.md` §2–3 expands both endpoints.

`references/right.md` §2.2–3 crosses parent sections.

| `references/right.md` | Context under §1 |

Apply `references/right.md` §2; current-state claims still use §1.

The §2 analysis in `references/right.md`, the §32 framework in `references/reporting-bugbounty.md`.

Global target §32 resolves without a filename.

### v1.0.0

Initial fixture.

Canonical artifacts are English-only.
Runtime replies follow the user.
Preserve source-language data.

EOF
{
  awk '/^\| Priority \| Type \|/ {copy=1} copy {print; if (++count == 1) exit}' "$DIR/SKILL.md"
  cat <<'EOF'
| 1 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 2 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 3 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 4 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 5 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 6 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 7 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 8 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 9 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 10 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 11 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 12 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 13 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 14 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 15 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 16 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
| 17 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §2 | Investigative |
| 18 | **Fixture Protocol** | `lint-fixture` | `references/right.md` §3 | Investigative |
EOF
} >> "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '## §2 Protocol' '' '### §2.1 Detail' '' '### §2.2 Detail' '' '## §3 Protocol' '' 'Protocol body.' > "$LINT_FIXTURE/references/right.md"
printf '%s\n' '## Protocol without a section number' > "$LINT_FIXTURE/references/wrong.md"
printf '%s\n' '## §0 Foundation' > "$LINT_FIXTURE/references/reporting-bugbounty.md"
for section in $(seq 4 32); do
  printf '## §%s Protocol\n' "$section" >> "$LINT_FIXTURE/references/reporting-bugbounty.md"
done
cat > "$LINT_FIXTURE/references/regex-catalog.md" <<'EOF'
# Minimal secret catalog

### AWS Access Key (CRITICAL)
```
\b(AKIA|ASIA)[0-9A-Z]{16}\b
```

### GitHub Classic PAT (CRITICAL)
```
\bghp_[A-Za-z0-9]{36}\b
```

### Microsoft Tenant GUID (LOW)
```
\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b
```
EOF
cat > "$LINT_FIXTURE/scripts/secret_scan.py" <<'EOF'
"""Minimal mirror fixture; no project dependencies."""
SEV_CRITICAL = "critical"
SEV_LOW = "low"
PATTERNS = [
    ("AWS_ACCESS_KEY", SEV_CRITICAL, "aws", r"\b(AKIA|ASIA)[0-9A-Z]{16}\b"),
    ("GH_PAT_CLASSIC", SEV_CRITICAL, "github", r"\bghp_[A-Za-z0-9]{36}\b"),
]
EOF
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-valid.out" 2>&1
VALID_RC=$?
if [ "$VALID_RC" -eq 0 ]; then
  ok "T11 lint accepts local, explicit external, and global protocol references"
else
  bad "T11 lint rejects a valid protocol fixture (exit $VALID_RC)"
fi
if grep -q '4 without version headers' "$SMOKE_TMP/lint-valid.out"; then
  ok "T11 lint reports unchecked reference headers explicitly"
else
  bad "T11 lint did not report reference header coverage"
fi
sed '1s/$/ /; 8s/$/ /' "$LINT_FIXTURE/SKILL.md" > "$SMOKE_TMP/SKILL.padded"
cp "$SMOKE_TMP/SKILL.padded" "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-padded.out" 2>&1
PADDED_RC=$?
if [ "$PADDED_RC" -eq 0 ]; then
  ok "T11 lint accepts trailing whitespace on frontmatter delimiters"
else
  bad "T11 lint and frontmatter parser disagreed on delimiters (exit $PADDED_RC)"
fi
cp "$LINT_FIXTURE/SKILL.md" "$SMOKE_TMP/SKILL.valid"
sed 's#references/right.md#references/wrong.md#g' "$LINT_FIXTURE/SKILL.md" > "$SMOKE_TMP/SKILL.bad"
cp "$SMOKE_TMP/SKILL.bad" "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-wrong.out" 2>&1
if [ "$?" -ne 0 ] && grep -q 'orphaned cross-reference.*§2' "$SMOKE_TMP/lint-wrong.out"; then ok "T11 lint rejects reference to wrong protocol file"; else bad "T11 lint accepted wrong protocol file"; fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
sed 's#See §2 in `references/right.md`#See `references/wrong.md` §2#' "$SMOKE_TMP/SKILL.valid" > "$SMOKE_TMP/SKILL.before-target"
cp "$SMOKE_TMP/SKILL.before-target" "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-before-target.out" 2>&1
if [ "$?" -ne 0 ] && grep -q 'orphaned cross-reference.*§2' "$SMOKE_TMP/lint-before-target.out"; then ok "T11 lint rejects a wrong file placed before its target"; else bad "T11 lint accepted a wrong file before its target"; fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
sed 's#See §2 in `references/right.md`#See §2.3 in `references/right.md`#' "$SMOKE_TMP/SKILL.valid" > "$SMOKE_TMP/SKILL.local-mask"
printf '%s\n' '' '## §2.3 Local heading' >> "$SMOKE_TMP/SKILL.local-mask"
cp "$SMOKE_TMP/SKILL.local-mask" "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-local-mask.out" 2>&1
if [ "$?" -ne 0 ] && grep -q 'orphaned cross-reference.*§2.3' "$SMOKE_TMP/lint-local-mask.out"; then ok "T11 lint does not mask an explicit wrong file with a local heading"; else bad "T11 lint masked an explicit wrong file with a local heading"; fi
cp "$LINT_FIXTURE/references/reporting-bugbounty.md" "$SMOKE_TMP/reporting-valid.md"
sed '/^## §31 Protocol$/d' "$SMOKE_TMP/reporting-valid.md" > "$LINT_FIXTURE/references/reporting-bugbounty.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-gap.out" 2>&1
GAP_RC=$?
if [ "$GAP_RC" -ne 0 ] && grep -q 'H2 section-number gaps.*§31' "$SMOKE_TMP/lint-gap.out"; then
  ok "T11 lint reports lexicographically late section gaps"
else
  bad "T11 lint missed a late section gap (exit $GAP_RC)"
fi
cp "$SMOKE_TMP/reporting-valid.md" "$LINT_FIXTURE/references/reporting-bugbounty.md"
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
sed 's#See §2 in `references/right.md` and \[right\](references/right.md).#See §2 in `references/wrong.md` (compare `references/right.md`).#' "$SMOKE_TMP/SKILL.valid" > "$SMOKE_TMP/SKILL.decoy"
cp "$SMOKE_TMP/SKILL.decoy" "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-decoy.out" 2>&1
if [ "$?" -ne 0 ] && grep -q 'orphaned cross-reference.*§2' "$SMOKE_TMP/lint-decoy.out"; then ok "T11 lint rejects a decoy file after the referenced file"; else bad "T11 lint accepted a decoy protocol file"; fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '`references/right.md` §2.4–2.6 promises all same-depth siblings.' >> "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '### §2.4 Detail' '### §2.6 Detail' >> "$LINT_FIXTURE/references/right.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-range-gap.out" 2>&1
RANGE_GAP_RC=$?
if [ "$RANGE_GAP_RC" -eq 1 ] && grep -q 'orphaned cross-reference.*§2.5' "$SMOKE_TMP/lint-range-gap.out"; then
  ok "T11 lint rejects a missing intermediate cross-reference section"
else
  bad "T11 lint accepted an incomplete cross-reference range (exit $RANGE_GAP_RC)"
fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '`references/right.md` §2 → §2.4-2.6 → `references/wrong.md` §2.5.' >> "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '## §2.5 Decoy' > "$LINT_FIXTURE/references/wrong.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-range-chain.out" 2>&1
RANGE_CHAIN_RC=$?
if [ "$RANGE_CHAIN_RC" -eq 1 ] && grep -q 'orphaned cross-reference.*§2.5' "$SMOKE_TMP/lint-range-chain.out"; then
  ok "T11 lint keeps the explicit owner through a range chain"
else
  bad "T11 lint let a decoy owner resolve a chained range (exit $RANGE_CHAIN_RC)"
fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '## §2 Protocol' '' '### §2.1 Detail' '' '### §2.2 Detail' '' '## §3 Protocol' '' 'Protocol body.' > "$LINT_FIXTURE/references/right.md"
printf '%s\n' '# Wrong' > "$LINT_FIXTURE/references/wrong.md"
printf '%s\n' '[broken](references/missing.md)' >> "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-link.out" 2>&1
LINK_RC=$?
if [ "$LINK_RC" -eq 1 ] && grep -q 'broken local Markdown link' "$SMOKE_TMP/lint-link.out"; then ok "T11 lint rejects broken local Markdown link"; else bad "T11 lint accepted or misclassified broken local link (exit $LINK_RC)"; fi
python3 "$DIR/scripts/check_links.py" "$LINT_FIXTURE" > "$SMOKE_TMP/link-contract.out" 2> "$SMOKE_TMP/link-contract.err"
LINK_CONTRACT_RC=$?
if [ "$LINK_CONTRACT_RC" -eq 1 ] && grep -q 'broken local Markdown link' "$SMOKE_TMP/link-contract.out" && [ ! -s "$SMOKE_TMP/link-contract.err" ]; then
  ok "T11 link checker emits findings on stdout without diagnostics"
else
  bad "T11 link checker violated its finding-stream contract (exit $LINK_CONTRACT_RC)"
fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
printf '%s\n' '[missing heading](references/right.md#absent-heading)' >> "$LINT_FIXTURE/SKILL.md"
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-fragment.out" 2>&1
FRAGMENT_RC=$?
if [ "$FRAGMENT_RC" -eq 1 ] && grep -q "missing Markdown fragment 'absent-heading'" "$SMOKE_TMP/lint-fragment.out"; then
  ok "T11 lint rejects a missing Markdown heading fragment"
else
  bad "T11 lint accepted a missing Markdown heading fragment"
fi
cp "$SMOKE_TMP/SKILL.valid" "$LINT_FIXTURE/SKILL.md"
# Drift fixture uses the full project catalog and scanner, but checks the exact mirror finding.
cp "$DIR/references/regex-catalog.md" "$LINT_FIXTURE/references/regex-catalog.md"
cp "$DIR/scripts/secret_scan.py" "$LINT_FIXTURE/scripts/secret_scan.py"
python3 - "$LINT_FIXTURE/scripts/secret_scan.py" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text()
if "(AKIA|ASIA)" not in text:
    raise SystemExit("scanner fixture no longer contains the expected catalog regex")
path.write_text(text.replace("(AKIA|ASIA)", "(BKIA|ASIA)", 1))
PY
BEFORE_CAT=$(grep -cE '^### .*\((CRITICAL|HIGH|MEDIUM|LOW)\)' "$LINT_FIXTURE/references/regex-catalog.md")
BEFORE_SCAN=$(grep -cE '^[[:space:]]*\("[A-Z][A-Z0-9_]*",[[:space:]]+SEV_' "$LINT_FIXTURE/scripts/secret_scan.py")
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-drift.out" 2>&1
DRIFT_RC=$?
AFTER_CAT=$(grep -cE '^### .*\((CRITICAL|HIGH|MEDIUM|LOW)\)' "$LINT_FIXTURE/references/regex-catalog.md")
AFTER_SCAN=$(grep -cE '^[[:space:]]*\("[A-Z][A-Z0-9_]*",[[:space:]]+SEV_' "$LINT_FIXTURE/scripts/secret_scan.py")
if [ "$DRIFT_RC" -ne 0 ] && grep -q 'Mirror drift' "$SMOKE_TMP/lint-drift.out" && [ "$BEFORE_CAT" = "$AFTER_CAT" ] && [ "$BEFORE_SCAN" = "$AFTER_SCAN" ]; then
  ok "T11 lint detects same-count mirror drift"
else
  bad "T11 lint missed same-count mirror drift (catalog=$BEFORE_CAT scanner=$BEFORE_SCAN)"
fi
cp "$DIR/scripts/secret_scan.py" "$LINT_FIXTURE/scripts/secret_scan.py"
python3 - "$LINT_FIXTURE/references/regex-catalog.md" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text()
if "(AKIA|ASIA)" not in text:
    raise SystemExit("scanner fixture no longer contains the expected catalog regex")
path.write_text(text.replace("(AKIA|ASIA)", "(BKIA|ASIA)", 1))
PY
/bin/bash "$DIR/scripts/lint.sh" "$LINT_FIXTURE" > "$SMOKE_TMP/lint-reverse-drift.out" 2>&1
if [ "$?" -ne 0 ] && grep -q 'scanner regex/severity is missing from the catalog' "$SMOKE_TMP/lint-reverse-drift.out"; then
  ok "T11 lint detects catalog-only regex changes with the reverse mirror check"
else
  bad "T11 lint accepted a catalog-only regex change"
fi

expect_rc 2 "T12 smoke rejects extra arguments" /bin/bash "$DIR/scripts/smoke_test.sh" "$DIR" extra

# T14 — canonical artifacts are English; runtime adaptation cannot rewrite them
expect_rc 0 "T14 language checker accepts fixtures and rejects prose regressions" python3 "$DIR/scripts/check_language.py" --self-test
if python3 "$DIR/scripts/check_language.py" "$DIR" > "$SMOKE_TMP/language.out" 2>&1; then
  ok "T14 canonical artifacts are English and runtime language policy is explicit"
else
  bad "T14 found non-English authored content or missing language policy"
  cat "$SMOKE_TMP/language.out"
fi
LANGUAGE_FIXTURE="$SMOKE_TMP/language-fixture"
mkdir -p "$LANGUAGE_FIXTURE/references"
cp "$DIR/SKILL.md" "$DIR/README.md" "$DIR/README.es.md" "$LANGUAGE_FIXTURE/"
printf '%s\n' 'User asks `busca persona` `language-fixture`.' > "$LANGUAGE_FIXTURE/references/fixture.md"
expect_rc 0 "T14 language checker accepts an explicitly marked inline-code fixture" python3 "$DIR/scripts/check_language.py" "$LANGUAGE_FIXTURE"
SPANISH_FIXTURE=$(python3 -c 'print("result" + "ados")')
printf '```text\nThe %s were fabricated.\n```\n' "$SPANISH_FIXTURE" > "$LANGUAGE_FIXTURE/references/fixture.md"
python3 "$DIR/scripts/check_language.py" "$LANGUAGE_FIXTURE" > "$SMOKE_TMP/language-fence.out" 2>&1
LANGUAGE_FENCE_RC=$?
if [ "$LANGUAGE_FENCE_RC" -eq 1 ] && grep -q 'non-English authored prose:' "$SMOKE_TMP/language-fence.out"; then
  ok "T14 language checker rejects authored prose inside a text fence"
else
  bad "T14 language checker accepted authored prose inside a text fence (exit $LANGUAGE_FENCE_RC)"
fi
printf 'The %s were fabricated. <!-- language-fixture-other -->\n' "$SPANISH_FIXTURE" >> "$LANGUAGE_FIXTURE/references/fixture.md"
python3 "$DIR/scripts/check_language.py" "$LANGUAGE_FIXTURE" > "$SMOKE_TMP/language-injection.out" 2>&1
LANGUAGE_INJECTION_RC=$?
if [ "$LANGUAGE_INJECTION_RC" -eq 1 ] && grep -q 'non-English authored prose:' "$SMOKE_TMP/language-injection.out"; then
  ok "T14 language checker rejects non-English prose disguised by a forged fixture marker"
else
  bad "T14 language checker accepted a forged fixture marker (exit $LANGUAGE_INJECTION_RC)"
fi

# T15 — Markdown parser honors fences, references, parentheses and HTML anchors
MARKDOWN_FIXTURE="$SMOKE_TMP/markdown-fixture"
mkdir -p "$MARKDOWN_FIXTURE/references"
printf '%s\n' '`' '`` unmatched `' > "$MARKDOWN_FIXTURE/references/malformed.md"
printf '%s\n' '# Skill' '[visible](references/malformed.md)' '' 'Canonical artifacts are English-only.' 'Runtime replies follow the user.' 'Preserve source-language data.' > "$MARKDOWN_FIXTURE/SKILL.md"
printf '%s\n' '# English' > "$MARKDOWN_FIXTURE/README.md"
SPANISH_HEADING=$(printf 'Instalaci\303\263n')
SPANISH_TITLE=$(printf 'Documentaci\303\263n')
{
  printf '%s\n' "# $SPANISH_TITLE" '' "## $SPANISH_HEADING" '' '[English](README.md)'
} > "$MARKDOWN_FIXTURE/README.es.md"
MARKDOWN_TIMEOUT="$SMOKE_TMP/markdown-timeout"
cat > "$MARKDOWN_TIMEOUT" <<'EOF'
#!/bin/sh
python3 - "$@" <<'PY'
import subprocess
import sys
command = [sys.executable, *sys.argv[1:]]
try:
    result = subprocess.run(command, timeout=5)
except subprocess.TimeoutExpired:
    raise SystemExit("Markdown checker did not terminate within 5 seconds")
raise SystemExit(result.returncode)
PY
EOF
chmod +x "$MARKDOWN_TIMEOUT"
if "$MARKDOWN_TIMEOUT" "$DIR/scripts/check_links.py" "$MARKDOWN_FIXTURE" > "$SMOKE_TMP/markdown-unclosed.out" 2>&1; then
  ok "T15 Markdown parser terminates on unmatched backticks"
else
  bad "T15 Markdown parser rejected or hung on unmatched backticks (exit $?)"
fi
if "$MARKDOWN_TIMEOUT" "$DIR/scripts/check_language.py" "$MARKDOWN_FIXTURE" > "$SMOKE_TMP/markdown-language.out" 2>&1; then
  ok "T15 language checker terminates on unmatched backticks"
else
  bad "T15 language checker hung or rejected unmatched backticks (exit $?)"
fi
LINK_FIXTURE="$SMOKE_TMP/link-parser-fixture"
mkdir -p "$LINK_FIXTURE/references"
printf '%s\n' '# Skill' '' '[missing][target]' '' '[target]: references/missing.md' '' '[parentheses](<references/guide(v2).md>)' > "$LINK_FIXTURE/SKILL.md"
printf '%s\n' '# Guide' '' '## Real Heading' '' '<a id="custom-anchor"></a>' '' '```html' '<a id="fabricated-anchor"></a>' '```' '' '<!-- <a id="commented-anchor"></a> -->' > "$LINK_FIXTURE/references/guide(v2).md"
printf '%s\n' '[anchor](references/guide(v2).md#custom-anchor)' '[fragment](<references/guide(v2).md#real-heading>)' '[fenced](references/guide(v2).md#fabricated-anchor)' '[commented](references/guide(v2).md#commented-anchor)' > "$LINK_FIXTURE/README.md"
printf '%s\n' '# Readme' > "$LINK_FIXTURE/README.es.md"
if python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-parser.out" 2> "$SMOKE_TMP/link-parser.err"; then
  bad "T15 link checker accepted a broken reference definition"
elif grep -q "broken local Markdown link 'references/missing.md'" "$SMOKE_TMP/link-parser.out" && [ "$(grep -c "missing Markdown fragment '.*-anchor'" "$SMOKE_TMP/link-parser.out")" -eq 2 ] && ! grep -Eq "missing Markdown fragment '(custom|real)-anchor'" "$SMOKE_TMP/link-parser.out" && [ ! -s "$SMOKE_TMP/link-parser.err" ]; then
  ok "T15 link checker validates reference definitions, parentheses and HTML anchors"
else
  bad "T15 link checker misparsed valid Markdown syntax"
fi
if python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-fake-anchor.out" 2>&1; then
  bad "T15 link checker accepted anchors from fenced code or comments"
elif [ "$(grep -c "missing Markdown fragment '.*-anchor'" "$SMOKE_TMP/link-fake-anchor.out")" -eq 2 ]; then
  ok "T15 link checker rejects anchors that exist only in code or comments"
else
  bad "T15 link checker did not reject both fabricated anchors"
fi
# Remove the intentionally broken anchor contract before testing parser isolation.
printf '%s\n' '# Readme' > "$LINK_FIXTURE/README.md"
# Local links cannot escape the skill root through traversal or symlinks.
printf '%s\n' '[escape](references/../../outside.md)' '[encoded](references/%2e%2e/%2e%2e/outside.md)' > "$LINK_FIXTURE/SKILL.md"
printf '%s\n' 'outside' > "$SMOKE_TMP/outside.md"
python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-escape.out" 2>&1
ESCAPE_RC=$?
if [ "$ESCAPE_RC" -eq 1 ] && [ "$(grep -c 'local Markdown link escapes skill root' "$SMOKE_TMP/link-escape.out")" -eq 2 ]; then
  ok "T15 link checker rejects traversal and encoded escapes outside the root"
else
  bad "T15 link checker accepted an out-of-root link (exit $ESCAPE_RC)"
fi
printf '%s\n' 'outside' > "$LINK_FIXTURE/references/inside.md"
ln -s "$LINK_FIXTURE/references/inside.md" "$LINK_FIXTURE/references/linked.md"
printf '%s\n' '[linked](references/linked.md)' > "$LINK_FIXTURE/SKILL.md"
python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-symlink.out" 2>&1
LINK_SYMLINK_RC=$?
if [ "$LINK_SYMLINK_RC" -eq 1 ] && grep -q 'symbolic Markdown link is not allowed' "$SMOKE_TMP/link-symlink.out"; then
  ok "T15 link checker rejects symlinked canonical targets"
else
  bad "T15 link checker accepted a symlinked target (exit $LINK_SYMLINK_RC)"
fi
rm -f "$LINK_FIXTURE/references/linked.md"
printf '%s\n' '[ok](<references/space name.md>)' > "$LINK_FIXTURE/SKILL.md"
printf '%s\n' '# Space' > "$LINK_FIXTURE/references/space name.md"
if python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-space.out" 2>&1; then
  ok "T15 link checker validates angle-bracket destinations containing spaces"
else
  bad "T15 link checker rejected a valid angle-bracket destination"
fi
printf '%s\n' '```text' '[fenced](references/missing.md)' '```' '<!-- [hidden](references/missing.md) -->' > "$LINK_FIXTURE/SKILL.md"
if python3 "$DIR/scripts/check_links.py" "$LINK_FIXTURE" > "$SMOKE_TMP/link-masked.out" 2>&1; then
  ok "T15 link checker ignores links inside comments and fences"
else
  bad "T15 link checker parsed links inside comments or fences"
fi
expect_rc 0 "T15 route checker ignores numbered headings inside fences" python3 "$DIR/scripts/check_routes.py" --self-test
if python3 "$DIR/scripts/check_links.py" --self-test > /dev/null 2>&1; then
  ok "T15 Markdown parser self-test passes"
else
  bad "T15 Markdown parser self-test failed"
fi

echo "──────── smoke: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] || exit 1
