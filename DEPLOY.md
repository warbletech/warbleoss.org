# Deploying warbleoss.org (GKE warble-byok)

warbleoss.org is served from the `warble-byok` GKE cluster, behind the shared GCE Ingress
`warble-demo`. Continuous deployment is `.github/workflows/deploy.yml`.

| Setting | Value |
|---|---|
| GCP project | `green-device-505513-k4` |
| Cluster / location | `warble-byok` / `us-central1-a` (region `us-central1`) |
| Image | `us-central1-docker.pkg.dev/green-device-505513-k4/warble/warbleoss-site:<sha>` |
| Namespace | `warbleoss` |
| Ingress | `warble-demo` (namespace `warbleoss`), global static IP `warble-demo-ip` (8.233.78.16) |
| Hosts on the Ingress | `warbleoss.org`, `www.warbleoss.org` (this site), `play.frakma.io` (not this site) |
| TLS | Cloudflare Origin CA cert in Secret `warble-demo-origin-tls` (not in git); Cloudflare proxies the hosts |

- **pull_request:** lint, link check, build the image, smoke it locally. No deploy.
- **push to `main` / manual run:** checks, then build + push the image tagged with the
  commit SHA, `kubectl apply` of `k8s/namespace.yaml`, `deployment.yaml` (with the commit
  image filled in), `service.yaml` and `ingress.yaml`, `kubectl rollout status`, and a smoke
  test of the public URL (waits for `/revision.txt` to equal the commit SHA).

Manifests applied by CI are namespaced only: the deploy service account cannot create
clusterroles/clusterrolebindings (warble-core #235).

Caddy listens on `$PORT` = 8080 (the Service `targetPort`), serves `/healthz` for the
probes and the GCE load-balancer health check, and runs as `nobody`.

## What is in `k8s/`

| File | Applied by CI | Notes |
|---|---|---|
| `namespace.yaml`, `deployment.yaml`, `service.yaml` | yes | `warbleoss-site`. `replicas` is deliberately unset (live runs 1 until warble-gcp-v3.0 #78). |
| `ingress.yaml` | yes | Ingress `warble-demo`: all three hosts, `warble-demo-ip`, the origin TLS Secret by name. |
| `reference/` | **no** | Copies of the `play-frakma-proxy` and `play-frakma-web` workloads, owned by warble-gcp-v3.0 and frakma-enterprise. See `reference/README.md`. |
| `cloudflare-dns/` | **no** | Manual DNS Job from PR #7. It still targets the old `warbleoss-ingress` / `warbleoss-ip` and conflicts with live DNS. Do not run it. Tracked in #10. |

The Ingress applied by CI lists exactly the three hosts above. Rules added by hand or by the
warble-gcp-v3.0 frontends overlay (for example `reflexion-play` / `phoenix-play.frakma.io`)
would be dropped by the next deploy, so add them to `ingress.yaml` first.

## One-time setup checklist

- [ ] **GitHub secrets.** In `warbletech/warbleoss.org` → Settings → Environments →
      `production` (create it; optionally restrict to `main`), add:
  - secret `GCP_WORKLOAD_IDENTITY_PROVIDER`
  - secret `GCP_SERVICE_ACCOUNT`
  - optional variable `SITE_URL` (default `https://warbleoss.org`)
  - remove the old `RAILWAY_TOKEN` / `RAILWAY_SERVICE` if present.
- [ ] **Workload Identity Federation.** The deploy service account must trust this repo.
      Add a `principalSet` binding on `attribute.repository` for `warbletech/warbleoss.org`,
      and if the provider's `attribute_condition` names other repos only, widen it, for example
      `assertion.repository in ["warbletech/warble-core", "warbletech/warbleoss.org"]`.
      ```sh
      gcloud iam workload-identity-pools providers describe <PROVIDER> \
        --workload-identity-pool <POOL> --location global \
        --project green-device-505513-k4 --format 'value(attributeCondition)'
      gcloud iam service-accounts add-iam-policy-binding <GCP_SERVICE_ACCOUNT> \
        --project green-device-505513-k4 --role roles/iam.workloadIdentityUser \
        --member "principalSet://iam.googleapis.com/<POOL_RESOURCE>/attribute.repository/warbletech/warbleoss.org"
      ```
      `<POOL_RESOURCE>` is the `projects/<number>/locations/global/workloadIdentityPools/<pool>`
      prefix of `GCP_WORKLOAD_IDENTITY_PROVIDER`.
- [ ] **Cluster access on warble-byok.** The deploy service account needs to get credentials
      for `warble-byok` and to apply Deployments, Services and Ingresses in namespace
      `warbleoss` (the `play-frakma-web` deploy in frakma-enterprise already uses
      `github-deployer@green-device-505513-k4.iam.gserviceaccount.com` on this cluster).
- [ ] **Already in place on warble-byok (nothing to do):** namespace `warbleoss`, the static IP
      `warble-demo-ip`, the Secret `warble-demo-origin-tls`, and DNS for `warbleoss.org` and
      `www.warbleoss.org` at Cloudflare pointing to 8.233.78.16.
- [ ] **Cloudflare DNS automation (optional).** Live DNS for `warbleoss.org` and `www` is `A 8.233.78.16` (`warble-demo-ip`, Ingress `warble-demo` on `warble-byok`). `k8s/cloudflare-dns/sync-dns.sh` (manual `dns-sync` workflow, plan by default) only creates missing A records and never changes or deletes existing ones; see its README. Use the warbleoss.org zone ID, not the frakma.io one.
- [ ] **Decommission Railway** once the GKE site is confirmed live.
