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
#   6. Local Markdown links and heading fragments
#   7. DRY violations (4-word shingle overlap between files)
#   8. Size advisories (SKILL.md line/word budget)
#   9. Catalog ↔ scanner mirror (regex-catalog.md tagged entries vs
#      secret_scan.py PATTERNS tuples, per severity, with the documented
#      catalog-only exceptions)
#  10. Reference header version drift
#  11. Frontmatter per the Agent Skills guide
#  12. Canonical language policy and investigation routes
#
# Portability: bash 3.2+, Python 3, and POSIX tools (awk/sed/grep -E/sort/comm).
# Works on macOS with BSD userland and on GNU coreutils. No rg, grep -P,
# or associative arrays.
#
# Fail closed on mandatory local tool failures (exit 2) rather than allowing
# an empty pipeline result to look like a clean check.
#
# Usage:
#   bash scripts/lint.sh                       # lint this skill
#   bash scripts/lint.sh /path/to/skill/dir    # lint any skill project
#
# Exit codes: 0 = clean, 1 = findings, 2 = errors
# ═══════════════════════════════════════════════════════════════════════════

set -o pipefail
export LC_ALL=C

SKILL_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
SKILL_DIR=$(cd "$SKILL_DIR" && pwd) || exit 2
if [ "$#" -gt 1 ]; then
  echo "Usage: $0 [skill-directory]" >&2
  exit 2
fi
SKILL_FILE="$SKILL_DIR/SKILL.md"
REF_DIR="$SKILL_DIR/references"
SCRIPTS_DIR="$SKILL_DIR/scripts"
LINT_SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)" || exit 2

for tool in python3 awk sed grep sort uniq comm find mktemp basename dirname head tail cut tr wc cat mv rm seq; do
  command -v "$tool" >/dev/null 2>&1 || { echo "ERROR: required tool not found: $tool" >&2; exit 2; }
done
for checker in check_links.py check_routes.py check_language.py frontmatter.py markdown_utils.py; do
  [[ -r "$LINT_SCRIPT_DIR/$checker" ]] || { echo "ERROR: required checker missing: $checker" >&2; exit 2; }
done

if [[ ! -f "$SKILL_FILE" ]]; then
  echo "ERROR: SKILL.md not found at $SKILL_FILE" >&2
  exit 2
fi

TMPDIR_LINT=$(mktemp -d "${TMPDIR:-/tmp}/osint-lint.XXXXXX") || exit 2
trap 'rm -rf "$TMPDIR_LINT"' EXIT

# ── Collect all markdown files ─────────────────────────────────────────────
ALL_FILES=("$SKILL_FILE")
if [[ -d "$REF_DIR" ]]; then
  find "$REF_DIR" -name "*.md" > "$TMPDIR_LINT/reference-files.raw" || { echo "ERROR: could not enumerate references" >&2; exit 2; }
  sort "$TMPDIR_LINT/reference-files.raw" > "$TMPDIR_LINT/reference-files" || { echo "ERROR: could not sort references" >&2; exit 2; }
  while IFS= read -r f; do
    ALL_FILES+=("$f")
  done < "$TMPDIR_LINT/reference-files"
fi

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
file_count() { wc -l < "$1" | tr -d '[:space:]' || return 2; }

# Relative paths own every heading, anchor, and reference; basenames do not.
declare_f() {
  if [[ "$1" == "$SKILL_FILE" ]]; then
    printf '%s\n' 'SKILL.md'
  else
    printf '%s\n' "${1#"$SKILL_DIR"/}"
  fi
}

# ── Shared parser outputs ───────────────────────────────────────────────────
# Keep the frontmatter delimiter probe in awk so parser-tool failures remain
# observable before invoking Python, and emit root-relative Markdown identities.
awk 'NR==1 {sub(/[ \t]+$/, ""); if ($0 != "---") exit} NR>1 {sub(/[ \t]+$/, ""); if ($0 == "---") {print NR; exit}}' "$SKILL_FILE" > "$TMPDIR_LINT/fm_end" || { echo "ERROR: could not parse frontmatter delimiters" >&2; exit 2; }
FM_END=$(cat "$TMPDIR_LINT/fm_end") || { echo "ERROR: could not read frontmatter delimiters" >&2; exit 2; }
: > "$TMPDIR_LINT/all-files" || exit 2
for file in "${ALL_FILES[@]}"; do
  declare_f "$file" >> "$TMPDIR_LINT/all-files" || exit 2
done

# frontmatter.py --summary emits name, description length, metadata.version,
# and compatibility length as tab-separated fields. Read license from the same
# parsed frontmatter block to avoid a second, inconsistent key extractor.
python3 "$LINT_SCRIPT_DIR/frontmatter.py" --summary "$SKILL_FILE" > "$TMPDIR_LINT/frontmatter.summary" || { echo "ERROR: could not parse frontmatter" >&2; exit 2; }
if [[ -n "$FM_END" ]]; then
  FM_LICENSE=$(sed -n "2,$((FM_END - 1))p" "$SKILL_FILE" | awk '/^license:/{sub(/^license:[[:space:]]*/, ""); gsub(/^"|"$/, ""); print; exit}') || { echo "ERROR: could not parse frontmatter license" >&2; exit 2; }
else
  FM_LICENSE=""
fi

# heading_lines() is the single fence-aware heading parser. Emit one TSV used
# by namespace, duplicate, and cross-reference checks instead of reparsing in awk.
cat > "$TMPDIR_LINT/headings.py" <<'PY' || { echo "ERROR: could not write heading parser" >&2; exit 2; }
import importlib.util
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
spec = importlib.util.spec_from_file_location("markdown_utils", Path(sys.argv[2]) / "markdown_utils.py")
markdown = importlib.util.module_from_spec(spec)
spec.loader.exec_module(markdown)
section = re.compile(r"^§?\s*(\d+(?:\.\d+)*)(?:[.)]|\s|$)")
label = re.compile(r"^(Stages?|Steps?)\s+(\d+(?:\.\d+)*)(?:[.)]|\s|$)", re.I)
for relative in Path(sys.argv[3]).read_text(encoding="utf-8").splitlines():
    path = root / relative
    lines = path.read_text(encoding="utf-8").splitlines()
    for number, heading in markdown.heading_lines("\n".join(lines)):
        depth = 0
        if 1 <= number <= len(lines):
            match = re.match(r"^ {0,3}(#{1,6})[ \t]+", lines[number - 1])
            if match:
                depth = len(match.group(1))
            elif number < len(lines) and re.match(r"^ {0,3}(=+|-+)[ \t]*$", lines[number]):
                depth = 2
        match = section.match(heading)
        if match and 2 <= depth <= 4:
            print(f"{relative}\tnumber\t{match.group(1)}")
            if depth == 2:
                print(f"{relative}\th2\t{match.group(1)}")
        match = label.match(heading)
        if match:
            kind = "stage" if match.group(1).lower().startswith("stage") else "step"
            print(f"{relative}\t{kind}\t{match.group(2)}")
PY
python3 "$TMPDIR_LINT/headings.py" "$SKILL_DIR" "$LINT_SCRIPT_DIR" "$TMPDIR_LINT/all-files" > "$TMPDIR_LINT/heading-records" 2> "$TMPDIR_LINT/heading-errors"
HEADING_RC=$?
if [[ $HEADING_RC -ne 0 ]]; then
  echo "ERROR: could not parse Markdown headings" >&2
  sed 's/^/         /' "$TMPDIR_LINT/heading-errors" >&2
  exit 2
fi
awk -F '\t' -v OFS='\t' '($2 == "number" || $2 == "step") {print $1, $3}' "$TMPDIR_LINT/heading-records" > "$TMPDIR_LINT/anchors" || { die "could not extract heading anchors"; exit 2; }

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 1: Frontmatter (Agent-skills spec)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 1: Frontmatter ─────────────────────────────────────────"

FM_DESC_LEN=-1
FM_NAME=""
FM_META_VERSION=""
FM_HAS_USEWHEN=0
FM_COMPAT_LEN=-1

if [[ -z "$FM_END" ]]; then
  high "SKILL.md: missing YAML frontmatter delimiters (---)"
else
  IFS=$'\t' read -r FM_NAME FM_DESC_LEN FM_META_VERSION FM_COMPAT_LEN < "$TMPDIR_LINT/frontmatter.summary" || { echo "ERROR: could not read frontmatter summary" >&2; exit 2; }
  sed -n "2,$((FM_END - 1))p" "$SKILL_FILE" > "$TMPDIR_LINT/frontmatter" || { echo "ERROR: could not extract frontmatter" >&2; exit 2; }

  # XML angle brackets are forbidden in frontmatter
  if grep -qE '[<>]' "$TMPDIR_LINT/frontmatter"; then
    high "frontmatter: XML angle brackets (< >) present — forbidden by the skills spec"
  fi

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
grep -m1 -E '^### v[0-9]+\.[0-9]+\.[0-9]+' "$SKILL_FILE" > "$TMPDIR_LINT/changelog-version.raw"
CHANGELOG_GREP_RC=$?
if [[ $CHANGELOG_GREP_RC -gt 1 ]]; then die "could not parse the Changelog version"; exit 2; fi
CHANGELOG_VERSION=$(sed -E 's/^### v([0-9]+\.[0-9]+\.[0-9]+).*/\1/' "$TMPDIR_LINT/changelog-version.raw") || { die "could not parse the Changelog version"; exit 2; }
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

# All numbered H2-H4 headings: "file<TAB>number".
awk -F '\t' -v OFS='\t' '$2 == "number" {print $1, $3}' "$TMPDIR_LINT/heading-records" > "$TMPDIR_LINT/headings" || { die "could not extract heading numbers"; exit 2; }

# H2-only integer sequence.
awk -F '\t' -v OFS='\t' '$2 == "h2" {split($3, parts, "."); print parts[1]}' "$TMPDIR_LINT/heading-records" > "$TMPDIR_LINT/h2_ints" || { die "could not extract H2 heading numbers"; exit 2; }
# Lexicographic and numeric+unique sorts of the integer sequence.
sort -u "$TMPDIR_LINT/h2_ints" -o "$TMPDIR_LINT/h2_ints_lex" || { die "could not sort heading numbers"; exit 2; }
sort -un "$TMPDIR_LINT/h2_ints" -o "$TMPDIR_LINT/h2_ints_num" || { die "could not sort heading numbers"; exit 2; }

# Every input sort requires its uniq preflight; pipefail alone cannot detect a
# failed uniq when its empty stdout still looks clean to awk.
sort "$TMPDIR_LINT/headings" | awk -F'\t' '{print $2}' > "$TMPDIR_LINT/heading-numbers.raw" || { die "could not detect duplicate section numbers"; exit 2; }
sort "$TMPDIR_LINT/heading-numbers.raw" -o "$TMPDIR_LINT/heading-numbers.sorted" || { die "could not sort duplicate section numbers"; exit 2; }
uniq "$TMPDIR_LINT/heading-numbers.sorted" > "$TMPDIR_LINT/heading-numbers" || { die "could not deduplicate section numbers"; exit 2; }
uniq -d "$TMPDIR_LINT/heading-numbers.sorted" > "$TMPDIR_LINT/dup_nums" || { die "could not detect duplicate section numbers"; exit 2; }
while IFS= read -r d; do
  [[ -z "$d" ]] && continue
  high "duplicate section number §$d — defined in multiple places:"
  awk -F'\t' -v D="$d" '$2 == D {print "         - " $1}' "$TMPDIR_LINT/headings" | sort -u || { die "could not format duplicate section owners"; exit 2; }
done < "$TMPDIR_LINT/dup_nums"

# Gaps in the H2-H4 integer sequence (0..max). comm requires both inputs
# in identical lexicographic order; sort -u provides that for both files.
MAXH2=$(tail -1 "$TMPDIR_LINT/h2_ints_num")
if [[ -z "$MAXH2" ]]; then
  medium "no numbered headings (H2-H4) found in any file"
else
  EXPECTED_INT_COUNT=$((MAXH2 + 1))
  seq 0 "$MAXH2" > "$TMPDIR_LINT/expected_ints" || { die "could not generate expected section sequence"; exit 2; }
  sort -n "$TMPDIR_LINT/expected_ints" -o "$TMPDIR_LINT/expected_ints.num" || { die "could not sort expected section sequence"; exit 2; }
  sort -u "$TMPDIR_LINT/expected_ints.num" -o "$TMPDIR_LINT/expected_ints.lex" || { die "could not sort expected section sequence"; exit 2; }
  comm -23 "$TMPDIR_LINT/expected_ints.lex" "$TMPDIR_LINT/h2_ints_lex" > "$TMPDIR_LINT/missing_ints" || { die "could not compare section sequence"; exit 2; }
  MISSING=$(head -12 "$TMPDIR_LINT/missing_ints" | tr '\n' ' ' | sed 's/ *$//') || { die "could not format missing sections"; exit 2; }
  MISSING_COUNT=$(wc -l < "$TMPDIR_LINT/missing_ints" | tr -d ' ') || { die "could not count missing sections"; exit 2; }
  if [[ "$MISSING_COUNT" != "$EXPECTED_INT_COUNT" ]] && [[ $MISSING_COUNT -gt 0 ]]; then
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

# Valid anchors: every numbered H2-H4 heading + every explicit Step label,
# retaining the root-relative owning file for scoped resolution.
awk -F '\t' -v OFS='\t' '($2 == "number" || $2 == "step") {print $1, $3}' "$TMPDIR_LINT/heading-records" > "$TMPDIR_LINT/anchors_by_file" || { die "could not extract heading anchors"; exit 2; }
cat "$TMPDIR_LINT/headings" "$TMPDIR_LINT/anchors_by_file" > "$TMPDIR_LINT/anchors_by_file.all" || { die "could not combine anchors"; exit 2; }
sort -u "$TMPDIR_LINT/anchors_by_file.all" > "$TMPDIR_LINT/anchors_by_file.sorted" || { die "could not sort anchors"; exit 2; }
mv "$TMPDIR_LINT/anchors_by_file.sorted" "$TMPDIR_LINT/anchors_by_file" || { die "could not publish anchors"; exit 2; }
cut -f2 "$TMPDIR_LINT/anchors_by_file" > "$TMPDIR_LINT/anchors.raw" || { die "could not extract anchors"; exit 2; }
sort -u "$TMPDIR_LINT/anchors.raw" > "$TMPDIR_LINT/anchors" || { die "could not sort global anchors"; exit 2; }

# Keep each target with the references/<file>.md names on its emitting line.
# Direct "§N in file.md" / "file.md §N" wording is binding. A left-to-right
# arrow chain inherits the previous file only when that file owns the target.
: > "$TMPDIR_LINT/refs_context"
for file in "${ALL_FILES[@]}"; do
  fname=$(declare_f "$file") || exit 2
  python3 "$LINT_SCRIPT_DIR/markdown_utils.py" --mask < "$file" > "$TMPDIR_LINT/visible.md" || { die "could not mask Markdown in $file"; exit 2; }
  awk -v F="$fname" -v ANCHORS="$TMPDIR_LINT/anchors_by_file" '
    BEGIN {
      while ((getline aline < ANCHORS) > 0) {
        split(aline, aparts, "\t")
        owners[aparts[1] SUBSEP aparts[2]] = 1
      }
      close(ANCHORS)
    }
    function collect_refs(    start, stop, path, count, offset) {
      count = 0
      offset = 0
      rest = line
      while (match(rest, /references\/[A-Za-z0-9._-]+(\/[A-Za-z0-9._-]+)*\.md/)) {
        start = offset + RSTART
        path = substr(rest, RSTART, RLENGTH)
        stop = start + RLENGTH - 1
        count++
        ref_pos[count] = start
        ref_end[count] = stop
        refs[count] = path
        offset = stop
        rest = substr(rest, RSTART + RLENGTH)
      }
      return count
    }
    function choose_ref(where, target_end, target,    i, before, before_end, after, after_start, gap, chain, base, first, had_previous, had_chain) {
      before = ""
      before_end = 0
      after = ""
      after_start = 0
      for (i = 1; i <= count; i++) {
        if (ref_pos[i] < where) { before = refs[i]; before_end = ref_end[i] }
        if (ref_pos[i] > target_end) { after = refs[i]; after_start = ref_pos[i]; break }
      }

      if (after != "") {
        gap = tolower(substr(line, target_end + 1, after_start - target_end - 1))
        gsub(/[`*_\[\]()]/, "", gap)
        gsub(/[[:space:]]+$/, "", gap)
        if (gap !~ /[;,.!?|]/ && gap ~ /(^|[[:space:]])in$/) return after
      }

      if (before != "") {
        gap = tolower(substr(line, before_end + 1, where - before_end - 1))
        if (gap !~ /[;,.!?|:]/) {
          chain = gap
          had_previous = chain ~ /§/ || chain ~ /(^|[^[:alnum:]_])sections?[[:space:]]+[0-9]/
          had_chain = chain ~ /(→|->|then|and|before|finish[[:space:]]+with|use|report|stages?|steps?|phases?)/
          gsub(/§[[:space:]]*[0-9]+(\.[0-9]+)*[[:space:]]*[-–—][[:space:]]*§[[:space:]]*[0-9]+(\.[0-9]+)*|§[[:space:]]*[0-9]+(\.[0-9]+)*[[:space:]]*[-–—][[:space:]]*[0-9]+(\.[0-9]+)*|§[[:space:]]*[0-9]+(\.[0-9]+)*/, "", chain)
          gsub(/sections?[[:space:]]+[0-9]+(\.[0-9]+)*([[:space:]]*[-–—][[:space:]]*[0-9]+(\.[0-9]+)*)?/, "", chain)
          gsub(/→|->|then|and|before|finish[[:space:]]+with|use|report|stages?|steps?|phases?/, "", chain)
          gsub(/[`*_\[\]()]/, "", chain)
          gsub(/[\047\342\200\231]s[[:space:]]*$/, "", chain)
          gsub(/[[:space:]:]/, "", chain)
          if (chain == "") {
            if (!had_previous && !had_chain) return before
            base = before
            first = target
            sub(/-.*/, "", first)
            if ((base SUBSEP first) in owners) return before
          }
        }
      }
      return ""
    }
    function emit_ref(raw, where, target_end,    target, named) {
      target = raw
      sub(/^§[[:space:]]*/, "", target)
      sub(/^sections?[[:space:]]+/, "", target)
      gsub(/sections?[[:space:]]*/, "", target)
      gsub(/stages?[[:space:]]*/, "", target)
      gsub(/[[:space:]]/, "", target)
      gsub(/–|—/, "-", target)
      sub(/§/, "", target)
      named = choose_ref(where, target_end, target)
      print F "\t" target "\t" named
    }
    {
      line = $0
      gsub(/\302\240/, "-", line)
      gsub(/\342\200\223/, "-", line)
      gsub(/\342\200\224/, "-", line)
      count = collect_refs()
      rest = line
      offset = 0
      while (match(rest, /§[[:space:]]*[0-9]+(\.[0-9]+)*[[:space:]]*[-–—][[:space:]]*§[[:space:]]*(sections?[[:space:]]+)?[0-9]+(\.[0-9]+)*|§[[:space:]]*[0-9]+(\.[0-9]+)*[[:space:]]*[-–—][[:space:]]*[0-9]+(\.[0-9]+)*|§[[:space:]]*[0-9]+(\.[0-9]+)*/)) {
        target = substr(rest, RSTART, RLENGTH)
        where = offset + RSTART
        emit_ref(target, where, where + RLENGTH)
        offset = where + RLENGTH
        rest = substr(line, offset + 1)
      }
      rest = tolower(line)
      offset = 0
      while (match(rest, /sections?[[:space:]]+[0-9]+(\.[0-9]+)*([[:space:]]*[-–—][[:space:]]*(sections?[[:space:]]+)?[0-9]+(\.[0-9]+)*)?/)) {
        target = substr(rest, RSTART, RLENGTH)
        where = offset + RSTART
        emit_ref(target, where, where + RLENGTH)
        offset = where + RLENGTH
        rest = substr(line, offset + 1)
      }
    }
  ' "$TMPDIR_LINT/visible.md" >> "$TMPDIR_LINT/refs_context" || { die "could not parse cross-references in $file"; exit 2; }
done
sort -u "$TMPDIR_LINT/refs_context" -o "$TMPDIR_LINT/refs_context" || { die "could not sort cross-references"; exit 2; }
XREF_ISSUES=0
FILE_ISSUES=0
while IFS=$'\t' read -r f r named; do
  [[ -z "$r" ]] && continue
  targets=("$r")
  if [[ "$r" == *-* ]]; then
    targets=()
    first="${r%%-*}"
    last="${r##*-}"
    python3 - "$first" "$last" "$LINT_SCRIPT_DIR/check_routes.py" "$TMPDIR_LINT/headings" > "$TMPDIR_LINT/range-targets" 2> "$TMPDIR_LINT/range-errors" <<'PY'
import importlib.util
from pathlib import Path
import sys

scripts = Path(sys.argv[3]).parent
sys.path.insert(0, str(scripts))
spec = importlib.util.spec_from_file_location("routes", sys.argv[3])
routes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(routes)
available = {line.split("\t", 1)[1] for line in Path(sys.argv[4]).read_text().splitlines()}
print("\n".join(routes.complete_range(sys.argv[1], sys.argv[2], available)))
PY
    RANGE_RC=$?
    if [ "$RANGE_RC" -ne 0 ]; then
      die "could not expand cross-reference range $r"
      sed 's/^/         /' "$TMPDIR_LINT/range-errors"
      exit 2
    fi
    while IFS= read -r target; do
      targets+=("$target")
    done < "$TMPDIR_LINT/range-targets"
  fi
  for target in "${targets[@]}"; do
    resolved=0
    missing_named=0
    if [[ -n "$named" ]]; then
      if awk -F'\t' -v F="$named" -v R="$target" '$1 == F && $2 == R {found=1} END {exit !found}' "$TMPDIR_LINT/anchors_by_file"; then
        continue
      fi
      if [ ! -f "$SKILL_DIR/$named" ]; then
        missing_named=1
      fi
    elif awk -F'\t' -v F="$f" -v R="$target" '$1 == F && $2 == R {found=1} END {exit !found}' "$TMPDIR_LINT/anchors_by_file"; then
      continue
    # Check 3 guarantees one global H2-H4 namespace.
    elif grep -qxF "$target" "$TMPDIR_LINT/anchors"; then
      resolved=1
    fi
    if [ "$resolved" -eq 0 ]; then
      if [ "$missing_named" -eq 1 ]; then
        high "$f: cross-reference §$target names a missing references/<file>.md"
        FILE_ISSUES=$((FILE_ISSUES + 1))
      else
        high "$f: orphaned cross-reference — §$target does not resolve in the associated references/<file>.md"
        XREF_ISSUES=$((XREF_ISSUES + 1))
      fi
    fi
  done
done < "$TMPDIR_LINT/refs_context"
if [[ $XREF_ISSUES -eq 0 && $FILE_ISSUES -eq 0 ]]; then
  REF_COUNT=$(wc -l < "$TMPDIR_LINT/refs_context" | tr -d ' ') || { die "could not count cross-references"; exit 2; }
  ok "all §N / Section-N cross-references resolve ($REF_COUNT unique)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 5: Referenced files exist
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 5: Referenced files exist ──────────────────────────────"
FILE_REF_ISSUES=0
LINK_REF_ISSUES=0
for file in "${ALL_FILES[@]}"; do
  fname=$(declare_f "$file") || exit 2
  grep -oE '(references|scripts)/[A-Za-z0-9._\-]+(/[A-Za-z0-9._\-]+)*\.(md|py|sh)' "$file" > "$TMPDIR_LINT/file-refs.raw" 2>/dev/null
  grep_rc=$?
  if [ "$grep_rc" -gt 1 ]; then die "could not parse file references in $file"; exit 2; fi
  sort -u "$TMPDIR_LINT/file-refs.raw" > "$TMPDIR_LINT/file-refs" || { die "could not sort file references in $file"; exit 2; }
  while IFS= read -r mref; do
    if [[ ! -e "$SKILL_DIR/$mref" ]]; then
      high "$fname: referenced file '$mref' does not exist"
      FILE_REF_ISSUES=$((FILE_REF_ISSUES + 1))
    fi
  done < "$TMPDIR_LINT/file-refs"
done
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 6: Local Markdown links ────────────────────────────────"
python3 "$LINT_SCRIPT_DIR/check_links.py" "$SKILL_DIR" > "$TMPDIR_LINT/markdown-links" 2> "$TMPDIR_LINT/markdown-link-errors"
LINK_CHECK_RC=$?
if [[ $LINK_CHECK_RC -eq 0 ]]; then
  if [[ -s "$TMPDIR_LINT/markdown-link-errors" ]]; then
    die "Markdown link checker emitted unexpected diagnostics:"
    sed 's/^/         /' "$TMPDIR_LINT/markdown-link-errors"
    exit 2
  fi
else
  if [[ $LINK_CHECK_RC -eq 1 && -s "$TMPDIR_LINT/markdown-links" ]] && ! grep -qF Traceback "$TMPDIR_LINT/markdown-links" && ! -s "$TMPDIR_LINT/markdown-link-errors"; then
    while IFS= read -r issue; do
      [ -n "$issue" ] || continue
      high "$issue"
      LINK_REF_ISSUES=$((LINK_REF_ISSUES + 1))
    done < "$TMPDIR_LINT/markdown-links"
  else
    die "Markdown link checker failed (exit $LINK_CHECK_RC):"
    cat "$TMPDIR_LINT/markdown-links" "$TMPDIR_LINT/markdown-link-errors" | sed 's/^/         /'
    exit 2
  fi
fi
if [[ $FILE_REF_ISSUES -eq 0 && $LINK_REF_ISSUES -eq 0 ]]; then
  ok "all referenced reference/ script files and local Markdown links resolve"
fi
if [[ -f "$SCRIPTS_DIR/secret_scan.py" ]]; then
  ok "scripts/secret_scan.py present"
else
  medium "scripts/secret_scan.py missing (§11 expects an executable secret scanner)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 7: DRY violations (4-word shingle overlap between files)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 7: DRY overlap ─────────────────────────────────────────"
n=${#ALL_FILES[@]}
: > "$TMPDIR_LINT/dry-files" || exit 2
: > "$TMPDIR_LINT/dry-counts" || exit 2
for ((i = 0; i < n; i++)); do
  rel=$(declare_f "${ALL_FILES[$i]}") || exit 2
  printf '%s\n' "$rel" >> "$TMPDIR_LINT/dry-files" || exit 2
  awk '{for (k = 1; k <= NF - 3; k++) print $k, $(k+1), $(k+2), $(k+3)}' "${ALL_FILES[$i]}" > "$TMPDIR_LINT/sh_$i.raw" || { die "could not build DRY shingles for $rel"; exit 2; }
  sort "$TMPDIR_LINT/sh_$i.raw" > "$TMPDIR_LINT/sh_$i.raw.sorted" || { die "could not sort DRY shingles for $rel"; exit 2; }
  uniq "$TMPDIR_LINT/sh_$i.raw.sorted" > "$TMPDIR_LINT/sh_$i" || { die "could not deduplicate DRY shingles for $rel"; exit 2; }
  ci=$(file_count "$TMPDIR_LINT/sh_$i") || { die "could not count DRY shingles for $rel"; exit 2; }
  printf '%s\t%s\n' "$rel" "$ci" >> "$TMPDIR_LINT/dry-counts" || exit 2
done

# Exact byte duplicates are violations even below the 50-shingle cutoff.
python3 - "$SKILL_DIR" "$TMPDIR_LINT/dry-files" > "$TMPDIR_LINT/duplicate-files" <<'PY'
import hashlib
from pathlib import Path
import sys

root = Path(sys.argv[1])
by_digest = {}
for relative in Path(sys.argv[2]).read_text(encoding="utf-8").splitlines():
    data = (root / relative).read_bytes()
    digest = hashlib.sha256(data).digest()
    by_digest.setdefault((digest, data), []).append(relative)
for group in by_digest.values():
    if len(group) > 1:
        print(group[0])
PY
DUPLICATE_RC=$?
if [[ $DUPLICATE_RC -ne 0 ]]; then die "could not detect exact duplicate files"; exit 2; fi
for ((i = 0; i < n; i++)); do
  ni=$(sed -n "$((i + 1))p" "$TMPDIR_LINT/dry-files") || { die "could not read DRY file identity"; exit 2; }
  ci=$(sed -n "$((i + 1))p" "$TMPDIR_LINT/dry-counts" | cut -f2) || { die "could not read DRY shingle count"; exit 2; }
  for ((j = i + 1; j < n; j++)); do
    nj=$(sed -n "$((j + 1))p" "$TMPDIR_LINT/dry-files") || { die "could not read DRY file identity"; exit 2; }
    cj=$(sed -n "$((j + 1))p" "$TMPDIR_LINT/dry-counts" | cut -f2) || { die "could not read DRY shingle count"; exit 2; }
    if awk -F '\t' -v I="$ni" -v J="$nj" '
      $1 == I && $2 == J {found=1}
      END {exit !found}
    ' "$TMPDIR_LINT/duplicate-files"; then
      medium "DRY exact duplicate: $ni <-> $nj"
      continue
    fi
    if [[ $ci -lt 50 || $cj -lt 50 ]]; then continue; fi
    comm -12 "$TMPDIR_LINT/sh_$i" "$TMPDIR_LINT/sh_$j" > "$TMPDIR_LINT/shared" || { die "could not compare DRY shingles"; exit 2; }
    common=$(file_count "$TMPDIR_LINT/shared") || { die "could not count shared shingles"; exit 2; }
    pi=$((common * 100 / ci))
    pj=$((common * 100 / cj))
    if [[ $pi -gt 15 && $pj -gt 15 ]]; then
      medium "DRY overlap: $ni <-> $nj — $common shared shingles (${pi}%/${pj}%)"
    fi
  done
done
ok "DRY overlap check complete"

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 8: Size advisories
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 8: Size ────────────────────────────────────────────────"
echo "  Line counts:"
total=0
for file in "${ALL_FILES[@]}"; do
  lc=$(wc -l < "$file" | tr -d ' ') || { die "could not count lines in $file"; exit 2; }
  total=$((total + lc))
  echo "    $(declare_f "$file"): $lc"
done
echo "    TOTAL: $total"

SKILL_LINES=$(wc -l < "$SKILL_FILE" | tr -d ' ') || { die "could not count SKILL.md lines"; exit 2; }
if [[ $SKILL_LINES -gt 500 ]]; then
  low "SKILL.md is $SKILL_LINES lines (target: <=500 to keep the router lean; hard guide limit is 5,000 words)"
fi
SKILL_WORDS=$(wc -w < "$SKILL_FILE" | tr -d ' ') || { die "could not count SKILL.md words"; exit 2; }
if [[ $SKILL_WORDS -gt 5000 ]]; then
  medium "SKILL.md is $SKILL_WORDS words — exceeds the 5,000-word guide limit; move detail to references/"
fi
if [[ $SKILL_LINES -le 500 && $SKILL_WORDS -le 5000 ]]; then
  ok "SKILL.md size: $SKILL_LINES lines / $SKILL_WORDS words (within budget)"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 9: Catalog ↔ scanner mirror (DRY enforcement, hard)
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 9: Catalog ↔ scanner mirror ───────────────────────────"
CATALOG_FILE="$SKILL_DIR/references/regex-catalog.md"
SCANNER_FILE="$SKILL_DIR/scripts/secret_scan.py"
if [[ ! -f "$CATALOG_FILE" ]]; then
  medium "Check 8 skipped: references/regex-catalog.md not found"
elif [[ ! -f "$SCANNER_FILE" ]]; then
  medium "Check 8 skipped: scripts/secret_scan.py not found"
else
  # Compare exact regex and severity pairs, not counts alone. The scanner ID
  # is decorative; the catalog heading cannot be normalized to it reliably.
  # Microsoft Tenant GUID remains the sole catalog-only exception.
  awk '
    /^### / {
      sev=""; title=""; capture=0; regex=""
      if ($0 ~ /\((CRITICAL|HIGH|MEDIUM|LOW)\)$/) {
        sev=$0; sub(/^.*\(/,"",sev); sub(/\)$/,"",sev)
        title=$0; sub(/^### /,"",title); sub(/ \([^)]*\)$/,"",title)
        in_secret=1
      }
      next
    }
    /^## / {in_secret=0; sev=""; title=""; capture=0; regex=""}
    in_secret && /^```$/ {if (capture) {print sev "\t" regex; capture=0; regex=""}; next}
    in_secret && sev != "" && title != "" && !capture && !/^[[:space:]]*$/ {capture=1}
    in_secret && capture {regex=regex $0 "\n"}
  ' "$CATALOG_FILE" > "$TMPDIR_LINT/catalog-patterns" || { die "could not parse the catalog patterns"; exit 2; }
  awk '
    /^[[:space:]]*\("[A-Z][A-Z0-9_]*",[[:space:]]+SEV_(CRITICAL|HIGH|MEDIUM|LOW),/ {
      line=$0; sub(/^[[:space:]]*\([^,]+,[[:space:]]+SEV_/,"",line)
      sev=line; sub(/,.*/,"",sev)
      sub(/^[^,]+,[[:space:]]*"[^"]*",[[:space:]]*/,"",line)
      if (line ~ /^r["\047]/) {sub(/^r["\047]/,"",line)} else {sub(/^["\047]/,"",line)}
      sub(/["\047]\),?[[:space:]]*$/,"",line)
      print toupper(sev) "\t" line "\n"
    }
  ' "$SCANNER_FILE" > "$TMPDIR_LINT/scanner-patterns" || { die "could not parse the scanner patterns"; exit 2; }
  sort -u "$TMPDIR_LINT/catalog-patterns" -o "$TMPDIR_LINT/catalog-patterns" || { die "could not sort catalog patterns"; exit 2; }
  sort -u "$TMPDIR_LINT/scanner-patterns" -o "$TMPDIR_LINT/scanner-patterns" || { die "could not sort scanner patterns"; exit 2; }
  if ! grep -q "^### Microsoft Tenant GUID (LOW)$" "$CATALOG_FILE"; then
    high "Mirror exception drift: Microsoft Tenant GUID (LOW) is missing from the catalog"
  fi
  cat_only_allowed=0
  : > "$TMPDIR_LINT/catalog-expected"
  while IFS=$'\t' read -r sev regex; do
    [ -n "$sev" ] || continue
    if [ "$sev" = LOW ] && [ "$regex" = '\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b' ]; then
      cat_only_allowed=$((cat_only_allowed + 1)); continue
    fi
    printf '%s\t%s\n' "$sev" "$regex" >> "$TMPDIR_LINT/catalog-expected"
  done < "$TMPDIR_LINT/catalog-patterns"
  sort -u "$TMPDIR_LINT/catalog-expected" -o "$TMPDIR_LINT/catalog-expected" || { die "could not sort expected catalog patterns"; exit 2; }
  drift=0
  while IFS= read -r pattern; do
    [ -z "$pattern" ] && continue
    if ! grep -qxF "$pattern" "$TMPDIR_LINT/scanner-patterns"; then
      high "Mirror drift: catalog regex/severity is missing or changed in the scanner: $pattern"
      drift=1
    fi
  done < "$TMPDIR_LINT/catalog-expected"
  while IFS= read -r pattern; do
    [ -z "$pattern" ] && continue
    if ! grep -qxF "$pattern" "$TMPDIR_LINT/catalog-expected"; then
      high "Mirror drift: scanner regex/severity is missing from the catalog: $pattern"
      drift=1
    fi
  done < "$TMPDIR_LINT/scanner-patterns"
  if ! cat_total=$(grep -cE '^[A-Z]+' "$TMPDIR_LINT/catalog-patterns"); then
    [[ -s "$TMPDIR_LINT/catalog-patterns" ]] && { die "could not count catalog patterns"; exit 2; }
    cat_total=0
  fi
  if ! scan_total=$(grep -cE '^[A-Z]+' "$TMPDIR_LINT/scanner-patterns"); then
    [[ -s "$TMPDIR_LINT/scanner-patterns" ]] && { die "could not count scanner patterns"; exit 2; }
    scan_total=0
  fi
  if ! expected_scan=$(grep -cE '^[A-Z]+' "$TMPDIR_LINT/catalog-expected"); then
    [[ -s "$TMPDIR_LINT/catalog-expected" ]] && { die "could not count expected scanner patterns"; exit 2; }
    expected_scan=0
  fi
  if [[ "$scan_total" -ne "$expected_scan" ]]; then
    high "Mirror total drift: catalog ${cat_total} tagged entries, scanner ${scan_total} tuples (expected ${expected_scan} after ${cat_only_allowed} catalog-only exception(s))"
    drift=1
  fi
  if [[ "$drift" -eq 0 ]]; then
    ok "Catalog ↔ scanner mirror consistent: ${cat_total} catalog entries, ${scan_total} scanner tuples, ${cat_only_allowed} catalog-only exception(s)"
  fi
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 10: Reference header version drift
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 10: Reference header versions ───────────────────────────"
if [[ -n "$FM_META_VERSION" ]]; then
  hdr_drift=0
  hdr_checked=0
  hdr_skipped=0
  for ref in "$SKILL_DIR"/references/*.md; do
    header_match=$(grep -m1 -oE 'OSINT Skill v[0-9]+\.[0-9]+\.[0-9]+' "$ref")
    header_rc=$?
    if [ "$header_rc" -gt 1 ]; then die "could not read the header version in $ref"; exit 2; fi
    if [ "$header_rc" -eq 1 ]; then
      hdr_skipped=$((hdr_skipped + 1))
      continue
    fi
    hdr_checked=$((hdr_checked + 1))
    hdr_ver=$(printf '%s\n' "$header_match" | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    extract_rc=$?
    if [ "$extract_rc" -gt 1 ]; then die "could not extract the header version in $ref"; exit 2; fi
    if [[ -n "$hdr_ver" && "$hdr_ver" != "$FM_META_VERSION" ]]; then
      medium "$(basename "$ref"): header says v$hdr_ver but metadata.version is $FM_META_VERSION"
      hdr_drift=1
    fi
  done
  if [[ $hdr_drift -eq 0 ]]; then
    ok "Reference headers with versions match metadata.version ($FM_META_VERSION; $hdr_checked checked, $hdr_skipped without version headers)"
  fi
else
  low "cannot compare reference headers: metadata.version missing"
fi

# ═══════════════════════════════════════════════════════════════════════════
# CHECK 11: Frontmatter per the Agent Skills guide
# ═══════════════════════════════════════════════════════════════════════════
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 11: Frontmatter (Agent Skills guide) ─────────────────"
FM_NAME_C="$FM_NAME"
FM_COMPAT_LEN="${FM_COMPAT_LEN:--1}"

if [[ ! "$FM_NAME_C" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  high "name '$FM_NAME_C' is not kebab-case (guide: letters, digits and hyphens only)"
elif [[ "$FM_NAME_C" == *claude* || "$FM_NAME_C" == *anthropic* ]]; then
  high "name '$FM_NAME_C' uses a reserved word (claude / anthropic)"
else
  ok "name is kebab-case: $FM_NAME_C"
fi

if [[ -z "$FM_END" ]] || grep -qE '[<>]' "$TMPDIR_LINT/frontmatter"; then
  if [[ -n "$FM_END" ]]; then
    high "description contains XML angle brackets (forbidden in frontmatter)"
  fi
elif [[ "$FM_DESC_LEN" -gt 1024 ]]; then
  high "description is ${FM_DESC_LEN} chars (max 1024)"
elif [[ "$FM_DESC_LEN" -lt 1 ]]; then
  high "description is empty"
else
  ok "description: ${FM_DESC_LEN} chars, no angle brackets"
fi

if [[ "$FM_COMPAT_LEN" -lt 0 ]]; then
  low "compatibility field absent (optional; 1-500 chars when present)"
elif [[ "$FM_COMPAT_LEN" -gt 500 || "$FM_COMPAT_LEN" -lt 1 ]]; then
  high "compatibility is ${FM_COMPAT_LEN} chars (guide allows 1-500)"
else
  ok "compatibility: ${FM_COMPAT_LEN} chars"
fi

if [[ -z "$FM_LICENSE" ]]; then
  low "license field absent (add it when publishing open source)"
else
  ok "license: $FM_LICENSE"
fi

TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
echo "── Check 12: Language and routes ────────────────────────────────"
POLICY_FILE="$TMPDIR_LINT/language"
ROUTES_FILE="$TMPDIR_LINT/routes"
POLICY_RC=0
python3 "$LINT_SCRIPT_DIR/check_language.py" "$SKILL_DIR" > "$POLICY_FILE" 2> "$POLICY_FILE.err" || POLICY_RC=$?
ROUTE_RC=0
python3 "$LINT_SCRIPT_DIR/check_routes.py" "$SKILL_DIR" > "$ROUTES_FILE" 2> "$ROUTES_FILE.err" || ROUTE_RC=$?
if [[ $POLICY_RC -eq 0 && $ROUTE_RC -eq 0 && ! -s "$POLICY_FILE.err" && ! -s "$ROUTES_FILE.err" ]]; then
  ok "canonical language policy and all advertised routes resolve"
else
    for spec in "$POLICY_RC:$POLICY_FILE" "$ROUTE_RC:$ROUTES_FILE"; do
      rc=${spec%%:*}
      output=${spec#*:}
      [[ $rc -eq 0 ]] && continue
# Reject tracebacks before treating a nonzero checker result as findings.
      if [[ $rc -ne 1 ]] || grep -qF Traceback "$output" "$output.err"; then
        die "language or route checker failed (exit $rc)"
        cat "$output" "$output.err" | sed 's/^/         /'
        exit 2
      fi
      if [[ -s "$output" && ! -s "$output.err" ]]; then
        while IFS= read -r issue; do high "$issue"; done < "$output"
      elif [[ -s "$output.err" && ! -s "$output" ]]; then
        while IFS= read -r issue; do high "$issue"; done < "$output.err"
      else
        die "language or route checker failed (exit $rc)"
        cat "$output" "$output.err" | sed 's/^/         /'
        exit 2
      fi
    done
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
