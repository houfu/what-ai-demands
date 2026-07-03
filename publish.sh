#!/bin/bash
# Sync the deck from the Nextcloud working copy into this repo, then commit + push.
# The working copy uses .otf fonts; the published copy uses .woff2 (license: no raw
# installable font files in the public repo). reveal.js is vendored in both.
set -euo pipefail

SRC="/Users/houfu/Nextcloud/2026/AI SCCE Talk"
REPO="$(cd "$(dirname "$0")" && pwd)"

# 1. index.html with font rewrite (otf/opentype -> woff2)
sed -e "s|\.otf') format('opentype')|.woff2') format('woff2')|g" \
    "$SRC/presentation/index.html" > "$REPO/index.html"

# 2. copy every image asset referenced by the deck
grep -oE "assets/[^'\"]+\.(png|jpg|jpeg|webp|svg|gif)" "$REPO/index.html" | sort -u | while read -r a; do
    cp "$SRC/presentation/$a" "$REPO/$a"
done

# 3. handout
cp "$SRC/handout.pdf" "$REPO/handout.pdf"

# 4. warn about any referenced .otf weight missing a .woff2 counterpart
grep -oE "assets/[^'\"]+\.woff2" "$REPO/index.html" | sort -u | while read -r f; do
    [ -f "$REPO/$f" ] || echo "WARNING: missing $f — convert the new weight with fonttools"
done

cd "$REPO"
git add -A
if git diff --cached --quiet; then
    echo "No changes to publish."
else
    git commit -m "Sync deck from working copy ($(date +%Y-%m-%d))"
    git push
    echo "Published. Live in ~1 min at https://houfu.github.io/what-ai-demands/"
fi
