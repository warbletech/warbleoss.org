# Cloudflare DNS for warbleoss.org (manual, create-only)

**Live setup.** `warbleoss.org` and `www.warbleoss.org` resolve to **8.233.78.16**, the
global address `warble-demo-ip`, which fronts Ingress `warble-demo` (namespace
`warbleoss`) on GKE `warble-byok`. Do not point them anywhere else without a plan.
Records live in the **warbleoss.org** Cloudflare zone, not the frakma.io zone.

`sync-dns.sh` is a safety net for (re)creating missing records. It is **not** run by
`deploy.yml` and not by any push: only by a manual `dns-sync` workflow dispatch, or by hand.

## What it does

| Existing records for a host | Result |
|---|---|
| none | creates `A host -> TARGET_IP` (only with `--apply`) |
| an `A` equal to `TARGET_IP` | `ok`, nothing to do (idempotent) |
| anything else (other IP, CNAME, AAAA) | `CONFLICT`: reported, never touched, exit code 2 |

- **Plan is the default.** Without `--apply` it only reads. It never updates and never deletes.
- It checks that `CF_ZONE_ID` resolves to `warbleoss.org` before doing anything.
- `TARGET_IP` is required (no default in the script), so it cannot silently repoint DNS.
- New records are DNS only (grey cloud) unless `PROXIED=true`.

The old Job/RBAC/`create-secret.sh` (#7) were removed. They looked up `ingress/warbleoss-ingress`
(another cluster), deleted CNAME/AAAA records and overwrote A records, which conflicts with
the live DNS.

## Run it

GitHub: Actions -> `dns-sync` -> Run workflow. `mode` defaults to `plan`. It needs secrets
`CF_API_TOKEN` (Zone:DNS:Edit on the warbleoss.org zone only) and `CF_ZONE_ID` in the
Environment `cloudflare-dns`.

By hand:

```sh
export CF_API_TOKEN=... CF_ZONE_ID=... TARGET_IP=8.233.78.16
k8s/cloudflare-dns/sync-dns.sh            # plan
k8s/cloudflare-dns/sync-dns.sh --apply    # create missing records only
```

Test locally against a mock API (no network, no token): `k8s/cloudflare-dns/test-sync-dns.sh`.
