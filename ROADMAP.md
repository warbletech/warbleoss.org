# Warble Flock Public Roadmap

> **Note:** This is a living Now / Next / Later roadmap for the public Apache-2.0 repositories under `github.com/warbletech`, not a delivery guarantee. Commercial WarbleCloud products and hosted services are outside this roadmap.
>
> **Foundation status:** WarbleCloud LLC is a Silver member of The Linux Foundation and the Agentic AI Foundation (AAIF), and a Contributor member of the Appia Foundation. Sandbox proposals have been submitted (`aaif/project-proposals#77`, `cncf/sandbox#563`, `cncf/sandbox#564`); these projects are **planned for foundation donation** and are **not** yet foundation-hosted projects. See [CNCF.md](CNCF.md).

## Now

- **Foundation Sandbox readiness:** Complete packaging, public container/Helm chart pulls, OpenSSF Scorecard (`>= 7.0` target), and external evaluator onboarding across:
  - [warble-army](https://github.com/warbletech/warble-army/blob/main/ROADMAP.md) (MCP tool registry, safety gates, and sandbox chart)
  - [fenward](https://github.com/warbletech/fenward) (cluster diagnostics & gated actions)
  - [thornward](https://github.com/warbletech/thornward) (scored Kubernetes manifest scanner)
  - [warble-oss](https://github.com/warbletech/warble-oss/blob/main/ROADMAP.md) (`WarbleApp` operator & FRAKMA community edition)
- **OSPO & contributor baseline:** Enforce DCO (`Signed-off-by:`), canonical `SECURITY.md` / `CODE_OF_CONDUCT.md`, and curated `good first issue` onboarding via [warbletech/community](https://github.com/warbletech/community).
- **Policy & auditability:** Align MCP/ACP gateway decision-record schemas and OPA policy supply-chain checks in [warble-policy-engine](https://github.com/warbletech/warble-policy-engine).

## Next

- **Signed supply chain & releases:** Tagged releases with SBOM attachments and signed images/charts across `warble-oss`, `warble-army`, `fenward`, and `thornward`.
- **Multi-org maintainer growth:** Onboard outside evaluators, contributors, and maintainers from multiple organizations (see [MAINTAINERS.md](MAINTAINERS.md)).
- **Public demo hardening:** Authenticated, scan-only public MCP endpoint at `mcp.warbleoss.org` with sample broken workloads for 15-minute evaluation.

## Later

- **Expanded protocol & conformance:** Broader A2A multi-agent interoperability, Kubernetes AI Conformance automation, and Appia conformity evidence exports.

## Open for community input

- Which integrations and use cases matter most to you? Open an issue in [warbletech/community](https://github.com/warbletech/community/issues) or join Saturday Office Hours.
