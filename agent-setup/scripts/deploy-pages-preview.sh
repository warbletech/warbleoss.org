#!/usr/bin/env bash
# Deploy warbleoss.org static door to Cloudflare Pages preview.
# Does NOT attach custom domains or edit DNS.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

rm -rf _site
mkdir -p _site/blog _site/guidelines
cp index.html 404.html revision.txt _site/
cp -r assets _site/
cp blog/*.html _site/blog/
cp guidelines/index.html _site/guidelines/
test -s _site/index.html
grep -q '<title>Warble OSS' _site/index.html

echo "Staging OK. Deploying Pages project warbleoss-org..."
if ! npx --yes wrangler pages project list 2>/dev/null | grep -q warbleoss-org; then
  npx --yes wrangler pages project create warbleoss-org --production-branch main || true
fi
npx --yes wrangler pages deploy _site --project-name=warbleoss-org --commit-dirty=true
echo
echo "Preview deployed. Do not CNAME warbleoss.org until human approve."
echo "mcp.warbleoss.org stays on Railway."
