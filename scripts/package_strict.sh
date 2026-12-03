#!/usr/bin/env bash
# package_strict.sh — emit a kebab-case-compliant zip for strict platforms
# (Claude.ai Settings > Capabilities > Skills requires name: kebab-case).
# The repo layout is never touched; the compliant copy is built in /tmp.
# Portable: bash 3.2+, BSD/GNU tar; no rsync needed.
set -euo pipefail
export LC_ALL=C
SRC="$(cd "$(dirname "$0")/.." && pwd)"
# Single source of truth: the skill name comes from SKILL.md frontmatter.
NAME="$(awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } /^name:/ { sub(/^name:[[:space:]]*/, ""); gsub(/"/, ""); print; exit }' "$SRC/SKILL.md")"
if ! [[ "$NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "ERROR: skill name '$NAME' is not kebab-case — fix SKILL.md frontmatter before packaging." >&2
  exit 1
fi
STAGE="$(mktemp -d /tmp/osint-strict.XXXXXX)"
trap 'rm -rf "$STAGE"' EXIT
DEST="$STAGE/$NAME"
ZIP="${1:-$PWD/$NAME-strict.zip}"
case "$ZIP" in
  /*) ;;
  *) ZIP="$PWD/$ZIP" ;;
esac

# Allowlist only distributable files: tar does not honor .gitignore, so a
# denylist could leak local research or credentials into the package.
mkdir -p "$DEST"
tar -C "$SRC" -cf - SKILL.md LICENSE references scripts | tar -C "$DEST" -xf -
for required in SKILL.md LICENSE references scripts; do
  [ -e "$DEST/$required" ] || { echo "ERROR: missing required package path: $required" >&2; exit 1; }
done

rm -f "$ZIP"
(cd "$STAGE" && zip -qr "$ZIP" "$NAME")
command -v zipinfo >/dev/null 2>&1 || { echo "ERROR: zipinfo is required to verify the package" >&2; exit 1; }
if ! ZIP_LIST=$(zipinfo -1 "$ZIP"); then
  rm -f "$ZIP"
  echo "ERROR: could not inspect the generated package" >&2
  exit 1
fi
if printf '%s\n' "$ZIP_LIST" | grep -Eq '(^|/)(\.atl|\.git|\.idea|\.vscode|\.env)(/|$)|(^|/)README(\.[^/]*)?$'; then
  rm -f "$ZIP"
  echo "ERROR: package contains local metadata or README files" >&2
  exit 1
fi
echo "[OK] strict package: $ZIP (folder: $NAME, name: $NAME)"
