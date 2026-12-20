# warbleoss.org

Static site for **Warble OSS**, the open-source home of **warble-flock**
(Thornward, Fenward, Starling-EX Community). The public umbrella repository
is still [warbletech/warble-army](https://github.com/warbletech/warble-army).

- **Live site:** <https://warbleoss.org> (Railway)
- **Try MCP:** <https://mcp.warbleoss.org> (MCP endpoint `POST /mcp`,
  health check `GET /health`). This is the community offering. It is deployed
  on Railway and stays there. It is not the enterprise IDP.
- **Code:** <https://github.com/warbletech/warble-army>

## What's on the landing page

| Section                 | Purpose                                                                |
| ----------------------- | ---------------------------------------------------------------------- |
| Hero + foundation pills | CNCF Sandbox applications submitted · Frakma-X LF wing                 |
| Flock cards             | Thornward, Fenward, Starling-EX Community                              |
| Easy start              | Good-first repos (`good first issue`) and /guidelines/                 |
| Try MCP / Install       | Live demo + Helm / local MCP                                           |
| Foundations             | CNCF vs LF table (honest status language)                              |
| Path to CNCF            | Readiness checklist + Sandbox → Graduation steps                       |
| Community               | [Discord](https://discord.gg/kAfR57mVDX) Office Hours + community repo |
| Blog                    | Token economics, agent platforms, and open foundations                 |
| Support                 | Contribute now · LFX Crowdfunding later · Enterprise                   |

## Repository layout

```text
index.html        landing page
404.html          not-found page
sitemap.xml       XML sitemap for search engines
robots.txt        crawler directives pointing to sitemap.xml
.well-known/      RFC 9116 security.txt
guidelines/       contributor guidelines (only index.html is copied into the image)
blog/             HTML posts plus Markdown sources (only *.html is copied into the image)
assets/           logos and blog.css
Caddyfile         static server config (site image)
Dockerfile        site image: Caddy + public static files
railway.json      Railway Dockerfile build & /healthz healthcheck config
k8s/              legacy GKE manifests (retired 2026-12-14)
revision.txt      deployed commit (stamped by CD; "dev" in git)
repos/            flock repositories as git submodules (not checked out in CI)
```

### Submodules

Related flock repositories are tracked as git submodules under `repos/`:

| Path                    | Repository                                                                |
| ----------------------- | ------------------------------------------------------------------------- |
| `repos/warble-army/`    | [warbletech/warble-army][warble-army] (flock umbrella)                    |
| `repos/thornward/`      | [warbletech/thornward][thornward] (scanner, formerly ShrikeOps)           |
| `repos/fenward/`        | [warbletech/fenward][fenward] (Kubernetes MCP, formerly Heron Ops)        |
| `repos/community/`      | [warbletech/community][community] (RFCs, WGs)                             |
| `repos/thornward-demo/` | [warbletech/thornward-demo][thornward-demo] (demos)                       |

[warble-army]: https://github.com/warbletech/warble-army
[thornward]: https://github.com/warbletech/thornward
[fenward]: https://github.com/warbletech/fenward
[community]: https://github.com/warbletech/community
[thornward-demo]: https://github.com/warbletech/thornward-demo

Clone with submodules. Every repository tracked here is public:

```bash
git clone --recurse-submodules https://github.com/warbletech/warbleoss.org.git
```

In an existing clone:

```bash
git submodule update --init --recursive
```

You do not need the submodules to work on the site itself.

## Develop

```bash
python3 -m http.server 8080
# open http://127.0.0.1:8080
```

## Deploy

The site runs on **Railway** (project `warbleoss`, service `warbleoss`, environment `production`) as a small Caddy image ([`Dockerfile`](Dockerfile), [`Caddyfile`](Caddyfile), [`railway.json`](railway.json)). Only `index.html`, `404.html`, `sitemap.xml`, `robots.txt`, `.well-known/security.txt`, `assets/`, `blog/*.html`, `guidelines/index.html`, and `revision.txt` are copied into the image.

[`.github/workflows/deploy-railway.yml`](.github/workflows/deploy-railway.yml):

- **Pull requests:** `docker build` and a local container smoke test (`/healthz`, HSTS header, tagline, `/guidelines/`, `/blog/`, `/sitemap.xml`, `/robots.txt`, `/.well-known/security.txt`, `/revision.txt`, and `404`).
- **Push to `main` / manual run:** the same checks, then stamp `revision.txt` with the commit SHA, deploy via `railway up --ci`, and smoke test `https://warbleoss.org`.

Setup (Railway project, `RAILWAY_TOKEN` secret, Cloudflare DNS) is in [DEPLOY.md](DEPLOY.md).

DNS: live `warbleoss.org` and `www.warbleoss.org` are Cloudflare CNAME records pointing at Railway (`6n0gs72b.up.railway.app` and `82otcw72.up.railway.app`) with Full (strict) TLS and `_railway-verify` TXT records. The legacy GKE cluster was retired on 14 Dec 2026.

Run the production image locally:

```bash
docker build -t warbleoss-site . && docker run --rm -p 8080:8080 warbleoss-site
curl -s localhost:8080/healthz   # ok
```

## Speaking rules (do not break)

| Say                                                     | Don't say                                  |
| ------------------------------------------------------- | ------------------------------------------ |
| "CNCF Sandbox applications submitted; not donated yet"  | "We are a CNCF project" (until accepted)   |
| "Frakma-X is our Linux Foundation wing"                 | "FRAKMA is an LF project" without Frakma-X |
| "LFX Crowdfunding planned after public OSS + community" | Implying funds are live before listing     |

## CNCF

See [CNCF.md](CNCF.md) for the CNCF Sandbox readiness checklist and steps.
Warble Cloud is a Linux Foundation member and an Agentic AI Foundation (AAIF)
Silver member (listed on [aaif.io/members](https://aaif.io/members)).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md),
[GOVERNANCE.md](GOVERNANCE.md), [MAINTAINERS.md](MAINTAINERS.md),
[ROADMAP.md](ROADMAP.md) and [SECURITY.md](SECURITY.md). Commits need a DCO
sign-off (`git commit -s`).

## Funding

**No funding campaign is live yet.** There is no GitHub Sponsors page, Open
Collective page or LFX Crowdfunding project for this project today, and nothing
on this site should be read as an active fundraiser.

The plan is to use [LFX Crowdfunding](https://crowdfunding.linuxfoundation.org/)
(no platform fee; the Linux Foundation holds and disburses funds) once the
project has a public maintainer group and a written spending policy. Funds
would not be for commercial Warble products. Until then, the most useful help is
code, reviews, docs, adopters and maintainers.
[.github/FUNDING.yml](.github/FUNDING.yml) is a commented placeholder
so the Sponsor button stays off until a real page exists.

## License

[Apache-2.0](LICENSE)
