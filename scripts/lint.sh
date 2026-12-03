#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════════
# lint.sh — Integrity linter for the OSINT skill project
#
# Validates SKILL.md + references/ against:
#   1. Agent-skills spec: frontmatter shape (name, description limits,
#      no XML angle brackets, metadata.version)
#   2. Version consistency (frontmatter metadata vs Changelog)
#   3. Global section-number namespace (uniqueness + sequential H2 coverage)
#   4. Cross-reference resolution (every §N / "Section N" resolves to a
#      real heading or Step label)
#   5. Referenced files exist (references/*.md, scripts/*)
#   6. DRY violations (4-word shingle overlap between files)
#   7. Size advisories (SKILL.md line/word budget)
#   8. Catalog ↔ scanner mirror (regex-catalog.md tagged entries vs
#      secret_scan.py PATTERNS tuples, per severity, with the documented
#      catalog-only exceptions)
#
# Portability: POSIX tools only (awk/sed/grep -E/sort/comm). Works on
# macOS bash 3.2 + BSD grep and on GNU coreutils. No rg, no grep -P,
# no associative arrays.
#
# Usage:
#   bash scripts/lint.sh                       # lint this skill
#   bash scripts/lint.sh /path/to/skill/dir    # lint any skill project
#
# Exit codes: 0 = clean, 1 = findings, 2 = errors
# ═══════════════════════════════════════════════════════════════════════════

export LC_ALL=C

SKILL_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
SKILL_FILE="$SKILL_DIR/SKILL.md"
REF_DIR="$SKILL_DIR/references"
SCRIPTS_DIR="$SKILL_DIR/scripts"

if [[ ! -f "$SKILL_FILE" ]]; then
  echo "ERROR: SKILL.md not found at $SKILL_FILE" >&2
  exit 2
fi

# ── Collect all markdown files ─────────────────────────────────────────────
ALL_FILES=("$SKILL_FILE")
if [[ -d "$REF_DIR" ]]; then
  while IFS= read -r f; do
    ALL_FILES+=("$f")
  done < <(find "$REF_DIR" -name "*.md" | sort)
fi

TMPDIR_LINT=$(mktemp -d "${TMPDIR:-/tmp}/osint-lint.XXXXXX") || exit 2
trap 'rm -rf "$TMPDIR_LINT"' EXIT

FINDINGS_HIGH=0
FINDINGS_MED=0
FINDINGS_LOW=0
ERRORS=0
TOTAL_CHECKS=0

high() { echo "[HIGH]   $*"; FINDINGS_HIGH=$((FINDINGS_HIGH + 1)); }
medium() { echo "[MEDIUM] $*"; FINDINGS_MED=$((FINDINGS_MED + 1)); }
low() { echo "[LOW]    $*"; FINDINGS_LOW=$((FINDINGS_LOW + 1)); }
# info(): notes about owner-accepted design decisions — reported but never
# counted as findings, so they do not affect the exit code.
info() { echo "[INFO]   $*"; }
ok() { echo "[OK]     $*"; }
die() { echo "ERROR:   $*" >&2; ERRORS=$((ERRORS + 1)); }

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 1: Frontmatter (Agent-skills spec)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 1: Frontmatter ─────────────────────────────────────────"

# Extract frontmatter: lines between the first and second '---' delimiter
awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {print NR; exit}' "$SKILL_FILE" > "$TMPDIR_LINT/fm_end"
FM_END=$(cat "$TMPDIR_LINT/fm_end")

FM_DESC_LEN=-1
FM_NAME=""
FM_META_VERSION=""
FM_HAS_USEWHEN=0

if [[ -z "$FM_END" ]]; then
  high "SKILL.md: missing YAML frontmatter delimiters (---)"
else
  sed -n "2,$((FM_END - 1))p" "$SKILL_FILE" > "$TMPDIR_LINT/frontmatter"

  # XML angle brackets are forbidden in frontmatter
  if grep -qE '[<>]' "$TMPDIR_LINT/frontmatter"; then
    high "frontmatter: XML angle brackets (< >) present — forbidden by the skills spec"
  fi

  FM_NAME=$(awk -F': *' '/^name:/{print $2; exit}' "$TMPDIR_LINT/frontmatter" | tr -d '\r' | tr -d '"'"'")
  if [[ -z "$FM_NAME" ]]; then
    high "frontmatter: required field 'name' missing"
  else
    # Letters, digits, hyphens only. Kebab-case is spec-preferred; Title-Case
    # (e.g. "OSINT-Skill") is accepted to match the on-disk folder and noted as LOW.
    if ! echo "$FM_NAME" | grep -qE '^[A-Za-z0-9-]+$'; then
      high "frontmatter: name '$FM_NAME' must contain only letters, digits, and hyphens (no spaces, no underscores)"
    fi
    if echo "$FM_NAME" | grep -q '[A-Z]'; then
      info "frontmatter: name '$FM_NAME' uses uppercase — spec recommends kebab-case ('osint-skill'); accepted to match the on-disk folder (owner decision)"
    fi
    if [[ ${#FM_NAME} -gt 64 ]]; then
      high "frontmatter: name exceeds 64 characters (${#FM_NAME})"
    fi
    case "$FM_NAME" in
      claude*|anthropic*) high "frontmatter: name must not start with 'claude' or 'anthropic' (reserved)" ;;
    esac
  fi

  # description: single-line double-quoted value
  FM_DESC_LEN=$(awk '/^description: *"/{s=substr($0, index($0, "\"")+1); sub(/" *$/, "", s); print length(s); exit}' "$TMPDIR_LINT/frontmatter")
  # NB: length() is byte-based under LC_ALL=C; the 1024 budget is treated as bytes.
  if [[ -z "$FM_DESC_LEN" ]]; then
    high "frontmatter: required field 'description' missing (or not a quoted single-line value)"
  elif [[ "$FM_DESC_LEN" -gt 1024 ]]; then
    high "frontmatter: description is $FM_DESC_LEN chars — exceeds the 1024-char limit"
  else
    ok "description length: $FM_DESC_LEN / 1024 chars"
    if grep -q 'Use when' "$TMPDIR_LINT/frontmatter"; then
      FM_HAS_USEWHEN=1
    else
      low "frontmatter: description lacks 'Use when' trigger phrasing (WHAT + WHEN required)"
    fi
  fi

  FM_META_VERSION=$(awk '/^  version:/{print $2; exit}' "$TMPDIR_LINT/frontmatter" | sed -e 's/"//g' -e "s/'//g")

  if [[ -z "$FM_META_VERSION" ]]; then
    medium "frontmatter: metadata.version missing (used for skill lifecycle tracking)"
  fi

  # name <-> folder identity check (skills map 'name' to their folder)
  if [[ -n "$FM_NAME" ]]; then
    DIR_BASENAME=$(basename "$SKILL_DIR")
    if [[ "$FM_NAME" == "$DIR_BASENAME" ]]; then
      ok "name '$FM_NAME' matches folder '$DIR_BASENAME'"
    elif [[ "$(echo "$FM_NAME" | tr '[:upper:]' '[:lower:]')" == "$(echo "$DIR_BASENAME" | tr '[:upper:]' '[:lower:]')" ]]; then
      echo "[INFO]   name '$FM_NAME' matches folder '$DIR_BASENAME' case-insensitively (advisory only: the strict package ships an exact-case osint-skill/ folder)"
    else
      high "name '$FM_NAME' does not match folder '$DIR_BASENAME' — rename the folder or update the 'name' field"
    fi
  fi
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 2: Version consistency
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 2: Version consistency ─────────────────────────────────"
CHANGELOG_VERSION=$(grep -E '^### v[0-9]+\.[0-9]+\.[0-9]+' "$SKILL_FILE" | head -1 | sed -E 's/^### v([0-9]+\.[0-9]+\.[0-9]+).*/\1/')
if [[ -z "$CHANGELOG_VERSION" ]]; then
  medium "SKILL.md: no Changelog entry of the form '### vX.Y.Z' found"
else
  ok "Changelog version: v$CHANGELOG_VERSION"
fi
if [[ -n "$FM_META_VERSION" && -n "$CHANGELOG_VERSION" && "$FM_META_VERSION" != "$CHANGELOG_VERSION" ]]; then
  high "version mismatch: metadata.version=$FM_META_VERSION but Changelog v$CHANGELOG_VERSION"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 3: Global section-number namespace
#          (H2-H4 numbers across ALL files share ONE namespace)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 3: Section-number namespace ────────────────────────────"

# All heading numbers, any level: "file<TAB>number"
# NOTE: parsed with byte-safe string functions (no ERE intervals, no multibyte
# regex classes) so behavior is identical on BSD awk under LC_ALL=C.
: > "$TMPDIR_LINT/headings"
for file in "${ALL_FILES[@]}"; do
  fname=$(basename "$file")
  awk -v F="$fname" '
    substr($0, 1, 1) == "#" {
      line = $0
      n = length(line); h = 0
      while (h < n && substr(line, h + 1, 1) == "#") h++
      if (h < 2 || h > 4) next
      rest = substr(line, h + 1)
      while (length(rest) > 0 && (substr(rest, 1, 1) == " " || substr(rest, 1, 1) == "\t")) rest = substr(rest, 2)
      if (index(rest, "\302\247") == 1) rest = substr(rest, 3)   # strip leading § (UTF-8 0xC2 0xA7)
      num = ""
      m = length(rest)
      for (i = 1; i <= m; i++) {
        c = substr(rest, i, 1)
        if (c ~ /[0123456789.]/) num = num c; else break
      }
      sub(/\.$/, "", num)
      if (num ~ /^[0-9][0-9.]*$/ && num !~ /\.$/) print F "\t" num
    }' "$file" >> "$TMPDIR_LINT/headings"
done

# H2-only integer sequence
: > "$TMPDIR_LINT/h2_ints"
for file in "${ALL_FILES[@]}"; do
  fname=$(basename "$file")
  awk '
    substr($0, 1, 1) == "#" {
      line = $0
      n = length(line); h = 0
      while (h < n && substr(line, h + 1, 1) == "#") h++
      if (h < 2 || h > 4) next
      rest = substr(line, h + 1)
      while (length(rest) > 0 && (substr(rest, 1, 1) == " " || substr(rest, 1, 1) == "\t")) rest = substr(rest, 2)
      if (index(rest, "\302\247") == 1) rest = substr(rest, 3)
      num = ""
      m = length(rest)
      for (i = 1; i <= m; i++) {
        c = substr(rest, i, 1)
        if (c ~ /[0123456789.]/) num = num c; else break
      }
      sub(/\.$/, "", num)
      split(num, parts, ".")
      if (parts[1] ~ /^[0-9]+$/) print parts[1]
    }' "$file" >> "$TMPDIR_LINT/h2_ints"
done
# Lexicographic and numeric+unique sorts of the integer sequence.
sort -u "$TMPDIR_LINT/h2_ints" -o "$TMPDIR_LINT/h2_ints_lex"
sort -un "$TMPDIR_LINT/h2_ints" -o "$TMPDIR_LINT/h2_ints_num"

# Duplicates on the full number (lex order is fine here)
sort "$TMPDIR_LINT/headings" | awk -F'\t' '{print $2}' | sort | uniq -d > "$TMPDIR_LINT/dup_nums"
while IFS= read -r d; do
  [[ -z "$d" ]] && continue
  high "duplicate section number §$d — defined in multiple places:"
  awk -F'\t' -v D="$d" '$2 == D {print "         - " $1}' "$TMPDIR_LINT/headings" | sort -u
done < "$TMPDIR_LINT/dup_nums"

# Gaps in the H2-H4 integer sequence (0..max). comm requires both inputs
# to be in the same sort order; we use numeric order so "10" does not sort
# before "9".
MAXH2=$(tail -1 "$TMPDIR_LINT/h2_ints_num")
if [[ -z "$MAXH2" ]]; then
  medium "no numbered headings (H2-H4) found in any file"
else
  seq 0 "$MAXH2" | sort -n > "$TMPDIR_LINT/expected_ints"
  MISSING=$(comm -23 "$TMPDIR_LINT/expected_ints" "$TMPDIR_LINT/h2_ints_num" | head -12 | tr '\n' ' ' | sed 's/ *$//')
  MISSING_COUNT=$(comm -23 "$TMPDIR_LINT/expected_ints" "$TMPDIR_LINT/h2_ints_num" | wc -l | tr -d ' ')
  if [[ $MISSING_COUNT -gt 0 ]]; then
    high "H2 section-number gaps in the global namespace ($MISSING_COUNT missing in 0..$MAXH2): §$MISSING${MISSING_COUNT:+ ...}"
  else
    ok "H2-H4 integer namespace complete: 0..$MAXH2, no gaps, no duplicates"
  fi
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 4: Cross-reference resolution
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 4: Cross-reference resolution ──────────────────────────"

# Valid anchors: every heading number + every "Step N(.N)" label
cut -f2 "$TMPDIR_LINT/headings" | sort -u > "$TMPDIR_LINT/anchors"
for file in "${ALL_FILES[@]}"; do
  grep -oE 'Steps? [0-9]+(\.[0-9]+)+' "$file" | sed -E 's/^Steps? //' >> "$TMPDIR_LINT/anchors.raw"
done 2>/dev/null
if [[ -f "$TMPDIR_LINT/anchors.raw" ]]; then
  sort -u "$TMPDIR_LINT/anchors.raw" >> "$TMPDIR_LINT/anchors"
fi
sort -u "$TMPDIR_LINT/anchors" -o "$TMPDIR_LINT/anchors"

# Extract references: §N(.N)* (incl. §N-M ranges) and "Section(s) N(.N)*"
: > "$TMPDIR_LINT/refs"
for file in "${ALL_FILES[@]}"; do
  fname=$(basename "$file")
  {
    grep -oE '§[0-9]+(\.[0-9]+)*(-[0-9]+(\.[0-9]+)*)?' "$file" 2>/dev/null | sed 's/^§//'
    grep -oiE 'sections? [0-9]+(\.[0-9]+)*' "$file" 2>/dev/null | sed -E 's/^[Ss]ections? //'
  } | awk -v F="$fname" '{print F "\t" $0}' >> "$TMPDIR_LINT/refs"
done

# Expand "N-M" ranges into both endpoints
: > "$TMPDIR_LINT/refs_exp"
while IFS=$'\t' read -r f r; do
  if echo "$r" | grep -qE '^[0-9]+(\.[0-9]+)*-[0-9]+(\.[0-9]+)*$'; then
    a=$(echo "$r" | cut -d- -f1)
    b=$(echo "$r" | cut -d- -f2)
    printf '%s\t%s\n%s\t%s\n' "$f" "$a" "$f" "$b" >> "$TMPDIR_LINT/refs_exp"
  else
    printf '%s\t%s\n' "$f" "$r" >> "$TMPDIR_LINT/refs_exp"
  fi
done < "$TMPDIR_LINT/refs"

XREF_ISSUES=0
sort -u "$TMPDIR_LINT/refs_exp" > "$TMPDIR_LINT/refs_exp_u"
while IFS=$'\t' read -r f r; do
  [[ -z "$r" ]] && continue
  if ! grep -qx "$r" "$TMPDIR_LINT/anchors" 2>/dev/null; then
    high "$f: orphaned cross-reference — §$r does not resolve to any heading or Step label"
    XREF_ISSUES=$((XREF_ISSUES + 1))
  fi
done < "$TMPDIR_LINT/refs_exp_u"
if [[ $XREF_ISSUES -eq 0 ]]; then
  ok "all §N / Section-N cross-references resolve ($(wc -l < "$TMPDIR_LINT/refs_exp_u" | tr -d ' ') unique)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 5: Referenced files exist
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 5: Referenced files exist ──────────────────────────────"
FILE_REF_ISSUES=0
for file in "${ALL_FILES[@]}"; do
  fname=$(basename "$file")
  for mref in $(grep -oE '(references|scripts)/[A-Za-z0-9._\-]+\.(md|py|sh)' "$file" 2>/dev/null | sort -u); do
    if [[ ! -e "$SKILL_DIR/$mref" ]]; then
      high "$fname: referenced file '$mref' does not exist"
      FILE_REF_ISSUES=$((FILE_REF_ISSUES + 1))
    fi
  done
done
if [[ $FILE_REF_ISSUES -eq 0 ]]; then
  ok "all referenced reference/ script files exist"
fi
if [[ -f "$SCRIPTS_DIR/secret_scan.py" ]]; then
  ok "scripts/secret_scan.py present"
else
  medium "scripts/secret_scan.py missing (§11 expects an executable secret scanner)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 6: DRY violations (4-word shingle overlap between files)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 6: DRY overlap ─────────────────────────────────────────"
n=${#ALL_FILES[@]}
for ((i = 0; i < n; i++)); do
  for ((j = i + 1; j < n; j++)); do
    ni=$(basename "${ALL_FILES[$i]}")
    nj=$(basename "${ALL_FILES[$j]}")
    awk '{for (k = 1; k <= NF - 3; k++) print $k, $(k+1), $(k+2), $(k+3)}' "${ALL_FILES[$i]}" | sort -u | head -500 > "$TMPDIR_LINT/sh_i"
    awk '{for (k = 1; k <= NF - 3; k++) print $k, $(k+1), $(k+2), $(k+3)}' "${ALL_FILES[$j]}" | sort -u | head -500 > "$TMPDIR_LINT/sh_j"
    ci=$(wc -l < "$TMPDIR_LINT/sh_i" | tr -d ' ')
    cj=$(wc -l < "$TMPDIR_LINT/sh_j" | tr -d ' ')
    if [[ -z "$(cat "$TMPDIR_LINT/sh_i")" || -z "$(cat "$TMPDIR_LINT/sh_j")" ]]; then continue; fi
    if [[ $ci -lt 50 || $cj -lt 50 ]]; then continue; fi
    common=$(comm -12 "$TMPDIR_LINT/sh_i" "$TMPDIR_LINT/sh_j" | wc -l | tr -d ' ')
    pi=$((common * 100 / ci))
    pj=$((common * 100 / cj))
    if [[ $pi -gt 15 && $pj -gt 15 ]]; then
      medium "DRY overlap: $ni <-> $nj — $common shared shingles (${pi}%/${pj}%)"
    fi
  done
done
ok "DRY overlap check complete"

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 7: Size advisories
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 7: Size ────────────────────────────────────────────────"
echo "  Line counts:"
total=0
for file in "${ALL_FILES[@]}"; do
  lc=$(wc -l < "$file" | tr -d ' ')
  total=$((total + lc))
  echo "    $(basename "$file"): $lc"
done
echo "    TOTAL: $total"

SKILL_LINES=$(wc -l < "$SKILL_FILE" | tr -d ' ')
if [[ $SKILL_LINES -gt 500 ]]; then
  low "SKILL.md is $SKILL_LINES lines (target: <=500 to keep the router lean; hard guide limit is 5,000 words)"
fi
SKILL_WORDS=$(wc -w < "$SKILL_FILE" | tr -d ' ')
if [[ $SKILL_WORDS -gt 5000 ]]; then
  medium "SKILL.md is $SKILL_WORDS words — exceeds the 5,000-word guide limit; move detail to references/"
fi
if [[ $SKILL_LINES -le 500 && $SKILL_WORDS -le 5000 ]]; then
  ok "SKILL.md size: $SKILL_LINES lines / $SKILL_WORDS words (within budget)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 8: Catalog ↔ scanner mirror (DRY enforcement, hard)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 8: Catalog ↔ scanner mirror ───────────────────────────"
CATALOG_FILE="$SKILL_DIR/references/regex-catalog.md"
SCANNER_FILE="$SKILL_DIR/scripts/secret_scan.py"
if [[ ! -f "$CATALOG_FILE" ]]; then
  medium "Check 8 skipped: references/regex-catalog.md not found"
elif [[ ! -f "$SCANNER_FILE" ]]; then
  medium "Check 8 skipped: scripts/secret_scan.py not found"
else
  # Count-based mirror check (robust to multi-line regex concatenation in
  # the scanner source): catalog headings vs PATTERNS tuples, per severity,
  # allowing a fixed catalog-only exception list.
  cat_total=$(grep -cE '^### .*\((CRITICAL|HIGH|MEDIUM|LOW)\)$' "$CATALOG_FILE")
  scan_total=$(grep -cE '^[[:space:]]*\("[A-Z][A-Z0-9_]*",[[:space:]]+SEV_' "$SCANNER_FILE")
  cat_only_allowed=0
  for exempt in "Microsoft Tenant GUID"; do
    grep -qE "^### ${exempt} \((CRITICAL|HIGH|MEDIUM|LOW)\)\$" "$CATALOG_FILE" && cat_only_allowed=$((cat_only_allowed + 1))
  done
  drift=0
  # Severity of the catalog-only exception (empty string if absent)
  exempt_sev=$(grep -E "^### (Microsoft Tenant GUID) \((CRITICAL|HIGH|MEDIUM|LOW)\)\$" "$CATALOG_FILE" | grep -oE '\((CRITICAL|HIGH|MEDIUM|LOW)\)' | tr -d '()' | head -1)
  for sev in CRITICAL HIGH MEDIUM LOW; do
    c=$(grep -cE "^### .*\(${sev}\)\$" "$CATALOG_FILE")
    sc=$(grep -cE "^[[:space:]]*\\(\"[A-Z][A-Z0-9_]*\",[[:space:]]+SEV_${sev}," "$SCANNER_FILE")
    # catalog-only exceptions absorb their severity's delta
    if [[ "${exempt_sev}" == "$sev" ]]; then
      c=$((c - 1))
    fi
    if [[ "$c" -ne "$sc" ]]; then
      high "Mirror drift on ${sev}: catalog has ${c}, scanner has ${sc} (SEV_${sev})"
      drift=1
    fi
  done
  expected_scan=$((cat_total - cat_only_allowed))
  if [[ "$scan_total" -ne "$expected_scan" ]]; then
    high "Mirror total drift: catalog ${cat_total} tagged entries, scanner ${scan_total} tuples (expected ${expected_scan} after ${cat_only_allowed} catalog-only exception(s))"
    drift=1
  fi
  if [[ "$drift" -eq 0 ]]; then
    ok "Catalog ↔ scanner mirror consistent: ${cat_total} catalog entries, ${scan_total} scanner tuples, ${cat_only_allowed} catalog-only exception(s)"
  fi
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 9: Reference header version drift
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 9: Reference header versions ────────────────────────────"
if [[ -n "$FM_META_VERSION" ]]; then
  hdr_drift=0
  for ref in "$SKILL_DIR"/references/*.md; do
    hdr_ver=$(grep -m1 -oE 'OSINT Skill v[0-9]+\.[0-9]+\.[0-9]+' "$ref" | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    if [[ -n "$hdr_ver" && "$hdr_ver" != "$FM_META_VERSION" ]]; then
      medium "$(basename "$ref"): header says v$hdr_ver but metadata.version is $FM_META_VERSION"
      hdr_drift=1
    fi
  done
  if [[ $hdr_drift -eq 0 ]]; then
    ok "Reference header versions match metadata.version ($FM_META_VERSION)"
  fi
else
  low "cannot compare reference headers: metadata.version missing"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 10: Frontmatter per the Agent Skills guide
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 10: Frontmatter (Agent Skills guide) ─────────────────"
fm_get() {
  awk -v key="$1" '
    NR==1 && /^---[[:space:]]*$/ { infm=1; next }
    infm && /^---[[:space:]]*$/ { exit }
    infm {
      line=$0
      if (line ~ "^" key ":") {
        sub("^" key ":[[:space:]]*", "", line)
        gsub(/^"|"$/, "", line)
        print line
        exit
      }
    }
  ' "$SKILL_FILE"
}
FM_NAME_C=$(fm_get name)
FM_DESC_RAW=$(fm_get description)
FM_COMPAT=$(fm_get compatibility)
FM_LICENSE=$(fm_get license)

if [[ ! "$FM_NAME_C" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  high "name '$FM_NAME_C' is not kebab-case (guide: letters, digits and hyphens only)"
elif [[ "$FM_NAME_C" == *claude* || "$FM_NAME_C" == *anthropic* ]]; then
  high "name '$FM_NAME_C' uses a reserved word (claude / anthropic)"
else
  ok "name is kebab-case: $FM_NAME_C"
fi

if [[ "$FM_DESC_RAW" == *"<"* || "$FM_DESC_RAW" == *">"* ]]; then
  high "description contains XML angle brackets (forbidden in frontmatter)"
elif [[ "$FM_DESC_LEN" -gt 1024 ]]; then
  high "description is ${FM_DESC_LEN} chars (max 1024)"
elif [[ "$FM_DESC_LEN" -lt 1 ]]; then
  high "description is empty"
else
  ok "description: ${FM_DESC_LEN} chars, no angle brackets"
fi

if [[ -z "$FM_COMPAT" ]]; then
  low "compatibility field absent (optional; 1-500 chars when present)"
else
  COMPAT_LEN=${#FM_COMPAT}
  if [[ "$COMPAT_LEN" -gt 500 || "$COMPAT_LEN" -lt 1 ]]; then
    high "compatibility is ${COMPAT_LEN} chars (guide allows 1-500)"
  else
    ok "compatibility: ${COMPAT_LEN} chars"
  fi
fi

if [[ -z "$FM_LICENSE" ]]; then
  low "license field absent (add it when publishing open source)"
else
  ok "license: $FM_LICENSE"
fi

# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY
# ═══════════════════════════════════════════════════════════════════════════
total_findings=$((FINDINGS_HIGH + FINDINGS_MED + FINDINGS_LOW))
echo ""
echo "────────────────────────────────────────────"
echo "  Checks:   $TOTAL_CHECKS"
echo "  HIGH:     $FINDINGS_HIGH"
echo "  MEDIUM:   $FINDINGS_MED"
echo "  LOW:      $FINDINGS_LOW"
echo "  ERRORS:   $ERRORS"
echo "  TOTAL:    $total_findings"
if [[ $ERRORS -gt 0 ]]; then
  echo "  Status:   ERRORS"
  exit 2
elif [[ $total_findings -eq 0 ]]; then
  echo "  Status:   CLEAN"
  exit 0
else
  echo "  Status:   ISSUES FOUND"
  exit 1
fi
