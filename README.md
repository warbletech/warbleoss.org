# warbleoss.org

Static site for **Warble OSS**, the open-source home of **warble-flock**
(Thornward, Fenward, Starling-EX Community). The public umbrella repository
is still [warbletech/warble-army](https://github.com/warbletech/warble-army).

- **Live site:** <https://warbleoss.org> (GKE)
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
guidelines/       contributor guidelines (only index.html is copied into the image)
blog/             HTML posts plus Markdown sources (only *.html is copied into the image)
assets/           logos and blog.css
Caddyfile         static server config (site image)
Dockerfile        site image: Caddy + index.html, 404.html, assets/, blog/*.html, guidelines/index.html
k8s/              GKE manifests (namespace, deployment, service, cert, ingress)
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

The site runs on GKE as a small Caddy image ([`Dockerfile`](Dockerfile),
[`Caddyfile`](Caddyfile), [`k8s/`](k8s/)). Only `index.html`,
`404.html`, `assets/`, `blog/*.html`, `guidelines/index.html` and `revision.txt` are copied into the image.

[`.github/workflows/deploy.yml`](.github/workflows/deploy.yml):

- **Pull requests:** link check, `docker build`, and a local container smoke test.
- **Push to `main` / manual run:** the same checks, then build/push to Artifact Registry and roll out on GKE to the
  `production` environment, then a smoke test that waits until
  `https://warbleoss.org/revision.txt` shows the pushed commit, and checks for
  a 200 status and the page title.

Setup (secrets, WIF, static IP, DNS) is in [DEPLOY.md](DEPLOY.md).

DNS: live `warbleoss.org` and `www` are `A 8.233.78.16` (`warble-demo-ip`, Ingress `warble-demo` on `warble-byok`).
[`k8s/cloudflare-dns/`](k8s/cloudflare-dns/README.md) holds a manual, plan-by-default, create-only sync. It never overwrites existing records and does not run on push.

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
