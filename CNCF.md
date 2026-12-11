# Path to CNCF

On 4 December 2026 Warble OSS submitted CNCF **Sandbox** applications
for [Fenward and Thornward](https://github.com/cncf/sandbox/issues/564)
(refiled after the rename; first filed as [#561 Heron Ops and ShrikeOps](https://github.com/cncf/sandbox/issues/561))
and for the [FRAKMA community edition](https://github.com/cncf/sandbox/issues/562)
(`warbletech/warble-oss`). This page tracks what is done and what is still
missing. Filing the applications does **not** complete a donation:
the projects are **not** CNCF projects until the CNCF Technical
Oversight Committee (TOC) votes to accept them and a Contribution Agreement is
signed. Issue #562 is currently postponed pending a scope decision.

Warble Cloud is a **Linux Foundation member** and an
**[Agentic AI Foundation (AAIF)](https://aaif.io) Silver member**
(Warble Cloud, `warblecloud-llc`, is listed as an active Silver member on
[aaif.io/members](https://aaif.io/members), checked 2026-12-03).
AAIF is the
Linux Foundation home of the Model Context Protocol (MCP) that our tools speak.

_Last reviewed: 2026-12-04._

## Candidate project

| Component                                                                      | Repository                                                                | What it is                                                |
| ------------------------------------------------------------------------------ | ------------------------------------------------------------------------- | --------------------------------------------------------- |
| Umbrella, Starling Lite MCP facade, tool registry, Helm chart `starling-ex-ce` | [warbletech/warble-army](https://github.com/warbletech/warble-army)       | Primary repo                                              |
| Fenward                                                                      | [warbletech/fenward](https://github.com/warbletech/fenward)           | Kubernetes MCP server (read-only by default, RBAC-scoped) |
| Thornward                                                                      | [warbletech/thornward](https://github.com/warbletech/thornward)           | Manifest / Helm scanner with a scored report              |
| Thornward demo                                                                 | [warbletech/thornward-demo](https://github.com/warbletech/thornward-demo) | Fixtures and CI demo                                      |

Not in scope: closed-source release channels, commercial SaaS, and products
outside the public Apache-2.0 repositories listed above. Frakma-X is a separate
Linux Foundation wing and is not part of this Sandbox application.

The final project name is still open. Accepted projects donate their trademarks
to CNCF, and a commercial product name must not be the name that is donated.

## Readiness checklist

Status is based on what exists in the repositories today.

| Requirement                                         | Status               | Where                                                                                                                                           |
| --------------------------------------------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Public source repositories                          | ✅ Done (2026-10-11) | [github.com/warbletech](https://github.com/warbletech)                                                                                          |
| Apache-2.0 license on in-scope repos                | ✅ Done              | `LICENSE` in warble-army, fenward, thornward, thornward-demo                                                                                  |
| Third-party dependency licenses on CNCF allowlist   | 🟡 In progress       | Go deps scanned (Apache-2.0, BSD-3-Clause, MIT, ISC); Thornward frontend (npm) not yet scanned                                                  |
| Code of Conduct                                     | ✅ Done              | [docs/cncf/CODE_OF_CONDUCT.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/CODE_OF_CONDUCT.md)                                |
| Contributing guide                                  | ✅ Done              | [docs/cncf/CONTRIBUTING.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/CONTRIBUTING.md)                                      |
| Security policy                                     | ✅ Done              | [docs/cncf/SECURITY.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/SECURITY.md)                                              |
| Governance                                          | 🟡 Seed              | [docs/cncf/PROJECT_GOVERNANCE.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/PROJECT_GOVERNANCE.md)                          |
| Maintainers file (Name, GitHub ID, Company columns) | 🟡 In progress       | Columns present in [docs/cncf/MAINTAINERS.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/MAINTAINERS.md); `fenward` and `thornward` have MAINTAINERS.md files |
| Maintainers from more than one organization         | ⬜ Not yet           | All current maintainers are from Warble                                                                                                         |
| Adopters file                                       | 🟡 Seed              | [docs/cncf/ADOPTERS.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/ADOPTERS.md): steward only                                |
| Public roadmap                                      | 🟡 In progress       | [docs/STARLING_EX_CE.md](https://github.com/warbletech/warble-army/blob/main/docs/STARLING_EX_CE.md); no dedicated `ROADMAP.md` yet             |
| Website                                             | ✅ Done              | [warbleoss.org](https://warbleoss.org)                                                                                                          |
| Live demo                                           | ✅ Done              | [mcp.warbleoss.org](https://mcp.warbleoss.org) (read-only)                                                                                      |
| Helm install                                        | ✅ Done              | `charts/starling-ex-ce`                                                                                                                         |
| Tagged releases                                     | 🟡 In progress       | Thornward and Fenward v0.1.0 (tagged before the rename); none yet for Starling Lite                                                                                      |
| Automated tests                                     | 🟡 In progress       | Thornward has tests and CI on master; Fenward tests and CI are on master                                                   |
| Public community channel                            | ✅ Done              | [Discord](https://discord.gg/kAfR57mVDX), weekly Office Hours                                                                                   |
| Trademark / project name ready to donate            | ⬜ Not yet           | Needs naming decision and legal review                                                                                                          |
| Contribution Agreement signatory                    | ⬜ Not yet           | Warblecloud, LLC; signs only after TOC acceptance                                                                                               |
| TAG presentation / General Technical Review (Day 0) | ⬜ Not yet           |                                                                                                                                                 |
| OpenSSF Best Practices badge                        | ⬜ Not yet           | Not required for Sandbox; **required** for Incubation                                                                                           |
| CLOMonitor score                                    | ⬜ Not yet           | CLOMonitor tracks CNCF projects after acceptance                                                                                                |
| Cloud Native Landscape / LFX Insights listing       | ⬜ After acceptance  |                                                                                                                                                 |

## Steps

### 1. Sandbox

1. **Applications submitted 4 Dec 2026** (this step is done):
   - [cncf/sandbox #564 — Fenward and Thornward](https://github.com/cncf/sandbox/issues/564) (supersedes [#561 — Heron Ops and ShrikeOps](https://github.com/cncf/sandbox/issues/561))
   - [cncf/sandbox #562 — FRAKMA community edition](https://github.com/cncf/sandbox/issues/562)
     (`warbletech/warble-oss`; currently postponed pending a scope decision)
2. **Pending:** TOC review and vote (applications are reviewed in batches,
   roughly every two months). The TOC may approve, ask for more information,
   or postpone. #562 is already postponed pending a scope decision.
3. **Pending, only if approved:** sign the Contribution Agreement, transfer
   trademarks and accounts, and complete CNCF onboarding.

These projects are **not** CNCF projects. Nothing has been donated or accepted.
Filing the applications does not complete the donation path.

### 2. Incubation

Requires, among others: a completed General Technical Review and governance
review, a public roadmap with a change process, a history of regular releases,
a documented security self-assessment and security-response roles, the
**OpenSSF Best Practices passing badge**, a public adopters list, and at least
three independent adopters that the TOC verifies through interviews.

### 3. Graduation

Requires, among others: maintainers from at least two organizations, an
org-balanced governance mechanism, a documented release process, a joint
security assessment with TAG Security and Compliance and a third-party security
review, the OpenSSF passing badge (silver or gold suggested), and verified
production adopters.

## How you can help

- Use Community Edition and tell us about it: add your organization to
  [ADOPTERS.md](https://github.com/warbletech/warble-army/blob/main/docs/cncf/ADOPTERS.md).
- Become a maintainer: we especially want maintainers from other organizations.
- Pick a [good first issue](https://github.com/search?q=org%3Awarbletech+label%3A%22good+first+issue%22+state%3Aopen&type=issues)
  or join Office Hours on [Discord](https://discord.gg/kAfR57mVDX).

## Sources

- [cncf/sandbox: how to apply](https://github.com/cncf/sandbox)
- [CNCF TOC: project lifecycle](https://github.com/cncf/toc/blob/main/process/README.md)
- [Incubation criteria](https://github.com/cncf/toc/blob/main/.github/ISSUE_TEMPLATE/template-incubation-application.md)
  and [Graduation criteria](https://github.com/cncf/toc/blob/main/.github/ISSUE_TEMPLATE/template-graduation-application.md)
- [OpenSSF Best Practices](https://www.bestpractices.dev/) and [CLOMonitor](https://clomonitor.io/)
