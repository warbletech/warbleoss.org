# Reference copies of the other warble-demo workloads (NOT applied by CI)

`warble-demo` on GKE `warble-byok` serves two products behind one Ingress:

| Host | Namespace / Service | Owned (and applied) by |
|---|---|---|
| warbleoss.org, www.warbleoss.org | `warbleoss` / `warbleoss-site` | **this repo**: `k8s/*.yaml`, via `deploy.yml` |
| play.frakma.io | `warbleoss` / `play-frakma-proxy` -> `play-frakma` / `play-frakma-web` | `warbletech/warble-gcp-v3.0` (`k8s/overlays/warble-byok/frontends`) and `warbletech/frakma-enterprise` (`k8s/play-web`, play-web image) |

The files here are reference copies, exported from the live cluster state recorded in
warble-gcp-v3.0, so the whole hand-applied stack is visible in one place. They are
**not** listed in `deploy.yml` and must not be applied from here:

- `play-frakma-proxy.yaml` has no `access-jwt` sidecar and no `play-subhosts.conf`.
  Applying it would strip both from the live proxy pod. Those come from the
  warble-gcp-v3.0 frontends overlay.
- `play-frakma.yaml` pins the play page by image digest. The play page is rolled out
  by the owners above, and a stale digest here would roll the page back.

The origin TLS Secret `warble-demo-origin-tls` is never committed. It is synced from
Secret Manager by `warble-gcp-v3.0/scripts/tls/`.
