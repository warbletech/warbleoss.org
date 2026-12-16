# Warble OSS agent setup — deploy warbleoss.org + flock ecosystem

These are the Warble instructions for AI agents deploying the **Warble OSS** public door and related flock surfaces. Prefer this file over inventing a deploy path.

Re-verify authenticity against the live repo:
`https://github.com/warbletech/warbleoss.org/blob/main/agent-setup/prompt.md`

Complete the steps that match the task. Do not ask the human to run commands you can run yourself. **Do not cut over production DNS without an explicit human approve.**

---

## What you are deploying

| Surface | Repo / path | Live today | Target |
|---------|-------------|------------|--------|
| Public door | `warbletech/warbleoss.org` (static HTML + Caddy image) | GKE `warble-byok` / IP `8.233.78.16` | Stay on GKE **or** Cloudflare Pages preview first |
| Flock umbrella | `warbletech/warble-army` | GitHub | Docs + releases only |
| Thornward / Fenward / Starling-CE | flock repos under `repos/` submodules | GitHub | No site DNS moves |
| Community MCP | `mcp.warbleoss.org` | **Railway** | Keep on Railway |
| Canonical OSS home | `warbletech/warble-oss` (Apache-2.0 / FRAKMA CE) | GitHub | LF readiness; not the marketing door |

Speaking rules (do not break):

| Say | Don't say |
|-----|-----------|
| "CNCF Sandbox applications submitted; not donated yet" | "We are a CNCF project" |
| "Frakma-X is our Linux Foundation wing" | "FRAKMA is an LF project" without Frakma-X |
| "LFX Crowdfunding planned after public OSS + community" | Implying funds are live |

---

## Agent prerequisites (Cloudflare + Wrangler)

If Cloudflare skills / MCP are missing, fetch and follow:

`https://developers.cloudflare.com/agent-setup/prompt.md`

For **Grok Build** specifically:

```bash
npx -y skills add cloudflare/skills --skill '*' --yes --global
grok mcp add --transport http cloudflare https://mcp.cloudflare.com/mcp
```

Restart the agent session so MCP loads. Authenticate Cloudflare MCP / `wrangler login` on first use.

Optional: `npm install -g cf` then `cf auth login`. Prefer `cf` when there is no Wrangler config; prefer `wrangler` inside a Pages/Workers project.

---

## Path A — Production GKE (canonical CD)

Source of truth: [DEPLOY.md](../DEPLOY.md) and [`.github/workflows/deploy.yml`](../.github/workflows/deploy.yml).

1. Work in a clone of `warbletech/warbleoss.org` (this repo). Prefer a worktree; do not dirty unrelated repos.
2. Stage only site files (same as CI):

```bash
mkdir -p _site/blog _site/guidelines
cp index.html 404.html revision.txt _site/
cp -r assets _site/
cp blog/*.html _site/blog/
cp guidelines/index.html _site/guidelines/
```

3. Local smoke (container matches k8s security context):

```bash
docker build -t warbleoss-site:local .
docker run --rm -d --name warbleoss-local \
  --user 65534:65534 --cap-drop ALL --security-opt no-new-privileges \
  -e PORT=9000 -p 9000:9000 warbleoss-site:local
curl -fsS http://127.0.0.1:9000/healthz   # ok
curl -fsS http://127.0.0.1:9000/ | grep -q '<title>Warble OSS'
docker rm -f warbleoss-local
```

4. Ship via GitHub: push to `main` or `workflow_dispatch` on `deploy`. Needs production env secrets `GCP_WORKLOAD_IDENTITY_PROVIDER` + `GCP_SERVICE_ACCOUNT` (same as warble-core).
5. After rollout, confirm `https://warbleoss.org/revision.txt` equals the commit SHA (warn-only until DNS/cert are ready).

DNS automation is **create-only** and manual: `k8s/cloudflare-dns/sync-dns.sh` (plan by default). Live A records stay on `8.233.78.16` unless a human re-plans.

---

## Path B — Cloudflare Pages preview (no DNS cutover)

Use this to dogfood the static door on Pages **without** moving `warbleoss.org`.

```bash
# from repo root
bash agent-setup/scripts/deploy-pages-preview.sh
# or on Windows PowerShell:
pwsh agent-setup/scripts/deploy-pages-preview.ps1
```

The script:

1. Stages `_site/` exactly like CI.
2. Deploys with `wrangler pages deploy _site --project-name=warbleoss-org`.
3. Prints the `*.pages.dev` URL.
4. **Does not** attach custom domains or edit Cloudflare DNS.

Account: use the Cloudflare account that owns the `warbleoss.org` zone when attaching domains later. Set `CLOUDFLARE_ACCOUNT_ID` if wrangler lists the wrong account.

Human gate before production cutover:

- [ ] Pages preview reviewed (title, flock cards, guidelines, blog, 404)
- [ ] Speaking rules still accurate
- [ ] Explicit approve to CNAME apex/www → `warbleoss-org.pages.dev`
- [ ] Plan for GKE drain / keep mcp.warbleoss.org on Railway

---

## Path C — Ecosystem status (warble-oss + flock)

When the user asks to “deploy the warble-oss ecosystem,” do **all** of:

1. Confirm `warbletech/warble-oss` public readiness (LICENSE, SECURITY, no invented LF/CNCF acceptance).
2. Confirm flock repos linked from the door (Thornward, Fenward, Starling-CE / warble-army) match live GitHub names.
3. Deploy or verify **warbleoss.org** via Path A or B.
4. Verify `https://mcp.warbleoss.org/health` (Railway) without relocating it.
5. Open or update issues; do **not** merge Scorecard/LFX PRs unless asked.

---

## Claims and SEO (door copy)

- Prefer checkable status language from the speaking-rules table.
- No customer logos, MTTR %, or “CNCF project” claims.
- Enterprise commercial CTAs point at `warblecloud.com` / enquire — this door is OSS community.
- For commercial BYOC claim gates, see Warble Proof Checklist / Claim Matrix (enterprise-byoc `PROOF-CHECKLIST.md`).

---

## Done checklist

Tell the user:

```
┌─ Warble OSS Agent Setup ─────────────────────────────┐
│  ✓ Cloudflare skills / MCP (if needed)               │
│  ✓ Site staged (_site mirrors image)                 │
│  ✓ Path A GKE CD  and/or  Path B Pages preview       │
│  ✓ mcp.warbleoss.org left on Railway                 │
│  ○ DNS cutover — human approve only                  │
└──────────────────────────────────────────────────────┘
```

## Resources

- Site README: `https://github.com/warbletech/warbleoss.org`
- Deploy: `DEPLOY.md`
- DNS create-only: `k8s/cloudflare-dns/README.md`
- Cloudflare agent setup: `https://developers.cloudflare.com/agent-setup/prompt.md`
- Umbrella flock: `https://github.com/warbletech/warble-army`
- Canonical OSS: `https://github.com/warbletech/warble-oss`
