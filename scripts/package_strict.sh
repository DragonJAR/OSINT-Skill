#!/usr/bin/env bash
# package_strict.sh — emit a kebab-case-compliant zip for strict platforms
# (Claude.ai Settings > Capabilities > Skills requires name: kebab-case).
# The repo layout is never touched; the compliant copy is built in /tmp.
# Portable: bash 3.2+, BSD/GNU.
set -eu
SRC="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d /tmp/osint-strict.XXXXXX)"
DEST="$STAGE/osint-skill"
ZIP="${1:-$PWD/osint-skill-strict.zip}"

# Copy everything except VCS metadata and local research material
rsync -a \
  --exclude .git \
  --exclude .DS_Store \
  --exclude __pycache__ \
  --exclude '*.pyc' \
  --exclude '*.swp' \
  --exclude '*.swo' \
  --exclude ignorar \
  --exclude 'osint-skill-strict.zip' \
  "$SRC/" "$DEST/"

# Lowercase the frontmatter name so strict validators accept it
if [ "$(uname)" = "Darwin" ]; then
  sed -i '' 's/^name: OSINT-Skill$/name: osint-skill/' "$DEST/SKILL.md"
else
  sed -i 's/^name: OSINT-Skill$/name: osint-skill/' "$DEST/SKILL.md"
fi

cd "$STAGE"
rm -f "$ZIP"
zip -qr "$ZIP" osint-skill
echo "[OK] strict package: $ZIP"
echo "     unzip it and upload the osint-skill folder (name: osint-skill)."
rm -rf "$STAGE"
