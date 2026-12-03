#!/usr/bin/env bash
# Build a clean, public-only deploy artifact in dist/.
# Deploy dist/ (never the repo root) so internal files (steering/, package.json,
# node_modules/, .git/) are never served on any host. See SECURITY.md.
set -euo pipefail
cd "$(dirname "$0")"

rm -rf dist
mkdir -p dist

# Public pages + code
cp index.html about.html work.html clients.html apply.html 404.html \
   fellowship.html project-teams.html community.html \
   careers.html students.html \
   styles.css script.js dist/

# Public asset directories
cp -R team testimonials Logos icons fonts img dist/

# Root-level public images
cp ProductSpaceLogoGU.png ProductSpaceLogoWhite.png product_space_icon.png favicon.png og-image.jpg dist/

# Host header configs that live in the web root (Cloudflare Pages/Netlify use _headers; Apache uses .htaccess)
if [ -f _headers ]; then cp _headers dist/; fi
if [ -f .htaccess ]; then cp .htaccess dist/; fi

echo "Built dist/ ($(find dist -type f | wc -l | tr -d ' ') files)"

# Strip non-web files that ride along in the asset dirs (client decks, office docs).
# Nothing links to them and they must not be served publicly. See SECURITY.md.
find dist -type f \( -name '*.pptx' -o -name '*.ppt' -o -name '*.docx' -o -name '*.doc' \
     -o -name '*.xlsx' -o -name '*.xls' -o -name '*.key' -o -name '*.numbers' \) -delete

echo "Pruned dist/ to $(find dist -type f | wc -l | tr -d ' ') public files ($(du -sh dist | cut -f1))"
