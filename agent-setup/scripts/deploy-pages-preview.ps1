# Deploy warbleoss.org static door to Cloudflare Pages preview.
# Does NOT attach custom domains or edit DNS.
# Requires: wrangler logged in; optional CLOUDFLARE_ACCOUNT_ID for the warbleoss.org zone account.

$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $Root

$Site = Join-Path $Root "_site"
if (Test-Path $Site) { Remove-Item -Recurse -Force $Site }
New-Item -ItemType Directory -Force -Path (Join-Path $Site "blog"), (Join-Path $Site "guidelines") | Out-Null

Copy-Item index.html, 404.html, revision.txt $Site
Copy-Item -Recurse assets $Site
Copy-Item (Join-Path $Root "blog\*.html") (Join-Path $Site "blog")
Copy-Item (Join-Path $Root "guidelines\index.html") (Join-Path $Site "guidelines")

if (-not (Test-Path (Join-Path $Site "index.html"))) { throw "_site/index.html missing" }
$title = Select-String -Path (Join-Path $Site "index.html") -Pattern "<title>Warble OSS" -Quiet
if (-not $title) { throw "index.html title does not contain Warble OSS" }

Write-Host "Staging OK. Deploying Pages project warbleoss-org..."
npx --yes wrangler pages project list 2>&1 | Out-Host
$create = npx --yes wrangler pages project list 2>&1 | Out-String
if ($create -notmatch "warbleoss-org") {
  npx --yes wrangler pages project create warbleoss-org --production-branch main 2>&1 | Out-Host
}

npx --yes wrangler pages deploy $Site --project-name=warbleoss-org --commit-dirty=true 2>&1 | Out-Host
Write-Host ""
Write-Host "Preview deployed. Do not CNAME warbleoss.org until human approve."
Write-Host "mcp.warbleoss.org stays on Railway."
