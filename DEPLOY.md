# Deploying warbleoss.org (Railway)

`warbleoss.org` is served from **Railway** using the Caddy static-site image defined in
[`Dockerfile`](Dockerfile), [`Caddyfile`](Caddyfile), and [`railway.json`](railway.json).
The legacy GKE deployment (`warble-green-device` / `k8s/`) was retired on 14 Dec 2026.

| Setting | Value |
|---|---|
| Host | Railway (`warble-cloud's Projects`) |
| Project / ID | `warbleoss` / `f4007717-da72-40e4-8d45-710c7eec72ed` |
| Service / ID | `warbleoss` / `4c03e380-b80a-49c0-96a6-485541a6d8d9` |
| Environment | `production` |
| Primary domains | `https://warbleoss.org` (apex) · `https://www.warbleoss.org` (301 → apex) |
| Railway fallback | `https://warbleoss-production.up.railway.app` |
| Health check | `GET /healthz` → `200 ok` |

## Continuous deployment

Railway service `warbleoss` is connected directly to `warbletech/warbleoss.org` (`main`)
for automatic GitHub deploys, and `Dockerfile` automatically stamps `/srv/revision.txt`
from Railway's `RAILWAY_GIT_COMMIT_SHA` build arg.

[`.github/workflows/deploy-railway.yml`](.github/workflows/deploy-railway.yml) handles CI verification:

- **Pull requests:** builds the Docker image and runs a local container smoke test verifying
  `/healthz`, `Strict-Transport-Security`, hero content, `/guidelines/`, `/blog/`,
  `/sitemap.xml`, `/robots.txt`, `/.well-known/security.txt`, `/revision.txt`, and `404`.
- **Push to `main` / manual `workflow_dispatch`:** runs the container checks, optionally runs
  `railway up --ci` if `RAILWAY_TOKEN` is set, waits for Railway's live rollout to serve the
  pushed commit in `/revision.txt`, and verifies the live site.

Caddy listens on `$PORT` (default `8080`), serves `/healthz` for Railway health checks, sends
`Strict-Transport-Security: max-age=31536000`, and runs as `nobody`.

## Manual deploy from CLI

```bash
git rev-parse HEAD > revision.txt
railway link --project f4007717-da72-40e4-8d45-710c7eec72ed --service warbleoss --environment production
railway up --ci
git checkout -- revision.txt
```

## Setup checklist

- **GitHub secret:** Add a Railway project token scoped to project `warbleoss` (`production`
  environment) as repository secret `RAILWAY_TOKEN` in
  `warbletech/warbleoss.org` → Settings → Secrets and variables → Actions.
- **Cloudflare DNS (`warbleoss.org` zone, SSL/TLS mode `Full (strict)`):**
  - `CNAME @` → `6n0gs72b.up.railway.app` (Cloudflare apex CNAME flattening)
  - `CNAME www` → `82otcw72.up.railway.app`
  - `TXT _railway-verify` → Railway verification token (keep in place for cert renewal)
  - `TXT _railway-verify.www` → Railway verification token (keep in place for cert renewal)
- **Public MCP demo (`mcp.warbleoss.org`):** Deployed separately on Railway (`starling-lite`
  project) via `CNAME mcp` → `p4a4cpbh.up.railway.app` (DNS only).

## Local container test

```bash
docker build -t warbleoss-site . && docker run --rm -p 8080:8080 warbleoss-site
curl -fsS http://127.0.0.1:8080/healthz
curl -fsSI http://127.0.0.1:8080/
```
