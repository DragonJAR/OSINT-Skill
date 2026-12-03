#!/usr/bin/env bash
# package_strict.sh — emit a kebab-case-compliant zip for strict platforms
# (Claude.ai Settings > Capabilities > Skills requires name: kebab-case).
# The repo layout is never touched; the compliant copy is built in a temporary
# directory and the destination is replaced only after verification.
# With no output argument, publish to ${OSINT_PACKAGE_DIR:-$HOME}/$NAME-strict.zip.
# Portable: bash 3.2+, BSD/GNU zip, zipinfo and find; no rsync needed.
set -euo pipefail
export LC_ALL=C
SRC="$(cd "$(dirname "$0")/.." && pwd -P)"

if [ "$#" -gt 1 ]; then
  echo "Usage: $0 [output.zip]" >&2
  exit 2
fi
for tool in python3 zip zipinfo find sort tr; do
  command -v "$tool" >/dev/null 2>&1 || { echo "ERROR: $tool is required to build the package" >&2; exit 2; }
done

# Fail closed rather than staging a tree that already violates the package contract.
if ! python3 "$SRC/scripts/frontmatter.py" --summary "$SRC/SKILL.md" > /dev/null; then
  echo "ERROR: could not parse frontmatter — fix SKILL.md before packaging." >&2
  exit 2
fi
if ! NAME=$(python3 "$SRC/scripts/frontmatter.py" --name "$SRC/SKILL.md"); then
  echo "ERROR: could not parse the skill name — fix SKILL.md frontmatter before packaging." >&2
  exit 2
fi
if ! [[ "$NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "ERROR: skill name '$NAME' is not kebab-case — fix SKILL.md frontmatter before packaging." >&2
  exit 1
fi
for required in SKILL.md LICENSE; do
  if [ -L "$SRC/$required" ]; then
    echo "ERROR: required package file is a symbolic link: $required" >&2
    exit 1
  fi
  [ -f "$SRC/$required" ] || { echo "ERROR: required package file is missing or is not a regular file: $required" >&2; exit 1; }
done
for required in references scripts; do
  [ -d "$SRC/$required" ] && [ ! -L "$SRC/$required" ] || { echo "ERROR: required package directory is missing or is a symbolic link: $required" >&2; exit 1; }
done

STAGE=$(mktemp -d "${TMPDIR:-/tmp}/osint-strict.XXXXXX") || exit 2
trap 'rm -rf "$STAGE"' EXIT
DEST="$STAGE/$NAME"
mkdir -p "$DEST"
ZIP="${1:-${OSINT_PACKAGE_DIR:-${HOME:-$PWD}}/$NAME-strict.zip}"
case "$ZIP" in
  /*) ;;
  *) ZIP="$PWD/$ZIP" ;;
esac
ZIP_DIR=$(dirname "$ZIP")
[ -d "$ZIP_DIR" ] || { echo "ERROR: destination directory does not exist: $ZIP_DIR" >&2; exit 1; }
ZIP_DIR=$(cd "$ZIP_DIR" && pwd -P) || exit 2
ZIP="$ZIP_DIR/$(basename "$ZIP")"
# Publishing into the input tree would mutate the project and invalidate the staged copy.
case "$ZIP" in
  "$SRC"/*|"$SRC") echo "ERROR: destination must be outside the skill source directory" >&2; exit 1 ;;
esac
if [ -d "$ZIP" ]; then
  echo "ERROR: destination must be a regular file, not a directory: $ZIP" >&2
  exit 1
fi
if [ -e "$ZIP" ] && [ ! -f "$ZIP" ]; then
  echo "ERROR: destination must be a regular file: $ZIP" >&2
  exit 1
fi

# Recursive allowlist: only regular files under these four roots may ship.
# Reject forbidden names before copying so credentials, metadata and backups
# can never enter the staged tree. Never follow symlinks.
find "$SRC/SKILL.md" "$SRC/LICENSE" "$SRC/references" "$SRC/scripts" \
  \( -type d -name __pycache__ -prune \) -o -print | sort > "$STAGE/source-paths"
while IFS= read -r path; do
  rel=${path#"$SRC/"}
  [ "$rel" = SKILL.md ] && cp "$path" "$DEST/SKILL.md" && continue
  [ "$rel" = LICENSE ] && cp "$path" "$DEST/LICENSE" && continue
  case "$path" in
    "$SRC/references"|"$SRC/scripts") continue ;;
    "$SRC/references/"*|"$SRC/scripts/"*) ;;
    *) echo "ERROR: path outside package roots: $path" >&2; exit 1 ;;
  esac
  rel=${path#"$SRC/"}
  component=${rel##*/}
  component_lower=$(printf '%s' "$component" | tr '[:upper:]' '[:lower:]') || exit 2
  case "$component_lower" in
    .*|*~|*.bak|*.orig|*.rej|*.swp|*.tmp|readme|readme.*)
      echo "ERROR: prohibited package file: $rel" >&2
      exit 1 ;;
  esac
  if [ -d "$path" ]; then
    [ ! -L "$path" ] || { echo "ERROR: symbolic link is not packaged: $rel" >&2; exit 1; }
    mkdir -p "$DEST/$rel"
    continue
  fi
  if [ ! -f "$path" ] || [ -L "$path" ]; then
    echo "ERROR: not a regular file: $rel" >&2
    exit 1
  fi
  case "$rel" in
    SKILL.md|LICENSE) ;;
    references/*.md|scripts/*.py|scripts/*.sh) ;;
    *) echo "ERROR: file is not allowlisted: $rel" >&2; exit 1 ;;
  esac
  [ -f "$path" ] && [ ! -L "$path" ] || { echo "ERROR: not a regular file: $rel" >&2; exit 1; }
  mkdir -p "$(dirname "$DEST/$rel")"
  cp "$path" "$DEST/$rel"
done < "$STAGE/source-paths"

# Also reject links encountered as directories (find -P reports them as links).
find "$SRC/references" "$SRC/scripts" -type l -print | while IFS= read -r path; do
  echo "ERROR: symbolic links are not packaged: ${path#"$SRC/"}" >&2
  exit 1
done > "$STAGE/link-errors" || { cat "$STAGE/link-errors" >&2; exit 1; }

TEMP_ZIP="$STAGE/package.zip"
(cd "$STAGE" && zip -qry "$TEMP_ZIP" "$NAME")
if ! ZIP_LIST=$(zipinfo -1 "$TEMP_ZIP"); then
  echo "ERROR: could not inspect the generated package" >&2
  exit 1
fi
printf '%s\n' "$ZIP_LIST" > "$STAGE/zip-list"
if grep -Eiq '(^|/)(\.atl|\.git|\.idea|\.vscode|\.env)(/|$)|(^|/)readme(\.[^/]*)?$|(^|/)\.env\.' "$STAGE/zip-list"; then
  echo "ERROR: package contains local metadata, README files or secret-like files" >&2
  exit 1
fi
for required in SKILL.md LICENSE; do
  if ! grep -qxF "$NAME/$required" "$STAGE/zip-list"; then
    echo "ERROR: package is missing $NAME/$required" >&2
    exit 1
  fi
done

# Verify the exact staged file set and bytes, not only a few ZIP entries.
cat > "$STAGE/verify_package.py" <<'PYVERIFY'
import hashlib
from pathlib import Path
import sys
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


if sys.argv[1] == "--manifest":
    root, prefix, output = Path(sys.argv[2]), sys.argv[3], Path(sys.argv[4])
    rows = []
    for path in sorted(root.rglob("*")):
        if path.is_file():
            name = prefix + "/" + path.relative_to(root).as_posix()
            rows.append(f"{name}\t{path.stat().st_size}\t{digest(path.read_bytes())}")
    output.write_text("\n".join(rows) + "\n", encoding="utf-8")
    raise SystemExit(0)
if sys.argv[1] == "--hash":
    with open(sys.argv[2], "rb") as fh:
        print(digest(fh.read()))
    raise SystemExit(0)
if sys.argv[1] != "--verify":
    raise SystemExit("ERROR: invalid package verifier invocation")
archive, root, expected_hash = sys.argv[2], Path(sys.argv[3]), sys.argv[4]
try:
    if expected_hash != "-":
        with open(archive, "rb") as fh:
            if digest(fh.read()) != expected_hash:
                raise SystemExit("ERROR: final package copy does not match the verified archive")
    expected = {}
    for line in (root / "staged-manifest").read_text(encoding="utf-8").splitlines():
        name, size, checksum = line.split("\t")
        expected[name] = (int(size), checksum)
    with zipfile.ZipFile(archive) as bundle:
        files = {name for name in bundle.namelist() if not name.endswith("/")}
        if files != set(expected):
            raise SystemExit("ERROR: package entries differ from the staged manifest")
        for name, (size, checksum) in expected.items():
            data = bundle.read(name)
            if len(data) != size or digest(data) != checksum:
                raise SystemExit(f"ERROR: package content differs from staging: {name}")
except (OSError, zipfile.BadZipFile, KeyError, ValueError) as error:
    raise SystemExit(f"ERROR: could not verify package contents: {error}") from error
PYVERIFY
python3 "$STAGE/verify_package.py" --manifest "$DEST" "$NAME" "$STAGE/staged-manifest" || { echo "ERROR: could not hash the staged package" >&2; exit 2; }
python3 "$STAGE/verify_package.py" --verify "$TEMP_ZIP" "$STAGE" - || exit 1
VERIFIED_SHA=$(python3 "$STAGE/verify_package.py" --hash "$TEMP_ZIP") || { echo "ERROR: could not hash the verified package" >&2; exit 2; }

# Copy the verified ZIP beside the destination, then rename it atomically.
if [ -e "$ZIP" ] && [ ! -f "$ZIP" ]; then
  echo "ERROR: destination must be a regular file: $ZIP" >&2
  exit 1
fi
FINAL_TMP=$(mktemp "$ZIP_DIR/.osint-package.XXXXXX") || exit 2
trap 'rm -rf "$STAGE"; rm -f "$FINAL_TMP"' EXIT
cp "$TEMP_ZIP" "$FINAL_TMP"
python3 "$STAGE/verify_package.py" --verify "$FINAL_TMP" "$STAGE" "$VERIFIED_SHA" || exit 1
mv -f "$FINAL_TMP" "$ZIP"
if [ ! -f "$ZIP" ] || [ -L "$ZIP" ]; then
  echo "ERROR: final destination is not a regular file: $ZIP" >&2
  exit 1
fi
echo "[OK] strict package: $ZIP (folder: $NAME, name: $NAME)"
