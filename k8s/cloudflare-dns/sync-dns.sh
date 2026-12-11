#!/usr/bin/env bash
# Create-only, idempotent Cloudflare DNS sync for warbleoss.org.
#
# Default is PLAN: it reads Cloudflare and prints what it would do, writing nothing.
# Pass --apply to create the records that are missing. It never updates or deletes.
#
# For every host in HOSTS it looks at the existing A/AAAA/CNAME records:
#   none                          -> create A host -> TARGET_IP   (only with --apply)
#   an A record equal to TARGET_IP -> ok, nothing to do
#   anything else                 -> CONFLICT: reported and left alone, exit code 2
#
# Environment:
#   CF_API_TOKEN   token with Zone:DNS:Edit (plan only needs read) on the warbleoss.org zone
#   CF_ZONE_ID     ID of the warbleoss.org zone (not the frakma.io zone)
#   TARGET_IP      IPv4 the A records should point at (required, no default).
#                  Live today: 8.233.78.16 = global address warble-demo-ip,
#                  Ingress warble-demo on GKE warble-byok.
#   HOSTS          space-separated names (default "warbleoss.org www.warbleoss.org")
#   EXPECTED_ZONE  zone name the ID must resolve to (default warbleoss.org)
#   PROXIED        true|false for newly created records (default false = DNS only)
#   CF_API_BASE    API base URL (default https://api.cloudflare.com/client/v4; tests override)
set -euo pipefail

apply=false
case "${1:-}" in
  "" | --plan) ;;
  --apply) apply=true ;;
  *) echo "usage: $0 [--plan|--apply]" >&2; exit 64 ;;
esac

: "${CF_API_TOKEN:?CF_API_TOKEN is required}"
: "${CF_ZONE_ID:?CF_ZONE_ID is required}"
: "${TARGET_IP:?TARGET_IP is required (live: 8.233.78.16, warble-demo-ip)}"
HOSTS="${HOSTS:-warbleoss.org www.warbleoss.org}"
EXPECTED_ZONE="${EXPECTED_ZONE:-warbleoss.org}"
PROXIED="${PROXIED:-false}"
api="${CF_API_BASE:-https://api.cloudflare.com/client/v4}"

[[ "$TARGET_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo "TARGET_IP '$TARGET_IP' is not an IPv4 address" >&2; exit 64; }
[[ "$PROXIED" == true || "$PROXIED" == false ]] || { echo "PROXIED must be true or false" >&2; exit 64; }

cf() { # cf METHOD PATH [JSON_BODY]; the token goes through curl's stdin config, not argv
  local method="$1" path="$2" body="${3:-}"
  local args=(-fsS --max-time 30 -X "$method" -K - -H "Content-Type: application/json")
  [ -n "$body" ] && args+=(-d "$body")
  printf 'header = "Authorization: Bearer %s"\n' "$CF_API_TOKEN" | curl "${args[@]}" "$api$path"
}

zone_name="$(cf GET "/zones/${CF_ZONE_ID}" | jq -r '.result.name // empty')"
if [ "$zone_name" != "$EXPECTED_ZONE" ]; then
  echo "zone ${CF_ZONE_ID} is '${zone_name:-unknown}', expected '$EXPECTED_ZONE'. Refusing to continue." >&2
  exit 1
fi

mode=PLAN; $apply && mode=APPLY
echo "mode=$mode zone=$zone_name target=$TARGET_IP proxied=$PROXIED"

conflicts=0
for host in $HOSTS; do
  records="$(cf GET "/zones/${CF_ZONE_ID}/dns_records?name=${host}&per_page=100" \
    | jq -c '[.result[] | select(.type=="A" or .type=="AAAA" or .type=="CNAME")]')"
  if [ "$(jq 'length' <<<"$records")" -eq 0 ]; then
    if $apply; then
      body="$(jq -nc --arg n "$host" --arg c "$TARGET_IP" --argjson p "$PROXIED" \
        '{type:"A",name:$n,content:$c,ttl:1,proxied:$p}')"
      cf POST "/zones/${CF_ZONE_ID}/dns_records" "$body" >/dev/null
      echo "created   $host A $TARGET_IP"
    else
      echo "would create $host A $TARGET_IP (re-run with --apply)"
    fi
  elif jq -e --arg ip "$TARGET_IP" 'any(.[]; .type=="A" and .content==$ip)' <<<"$records" >/dev/null; then
    echo "ok        $host already has A $TARGET_IP"
  else
    echo "CONFLICT  $host has existing record(s), left untouched: $(jq -r 'map(.type+" "+.content) | join(", ")' <<<"$records")"
    conflicts=$((conflicts + 1))
  fi
done

if [ "$conflicts" -gt 0 ]; then
  echo "$conflicts host(s) have conflicting records. Nothing was changed for them; fix them by hand in Cloudflare." >&2
  exit 2
fi
