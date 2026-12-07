#!/usr/bin/env bash
# Local test for sync-dns.sh against a mock Cloudflare API. Needs python3, jq, curl. No network, no token.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"; trap 'kill "${srv:-0}" 2>/dev/null || true; rm -rf "$tmp"' EXIT

cat >"$tmp/mock.py" <<'PY'
import json, sys, re
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs
state = {"zone": "warbleoss.org", "records": json.load(open(sys.argv[2])), "writes": 0, "auth": None}
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def send(self, obj, code=200):
        b = json.dumps(obj).encode(); self.send_response(code)
        self.send_header("Content-Type", "application/json"); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self):
        u = urlparse(self.path)
        if u.path == "/state": return self.send({"writes": state["writes"], "records": state["records"]})
        if re.fullmatch(r"/zones/[^/]+", u.path): return self.send({"result": {"name": state["zone"]}})
        if u.path.endswith("/dns_records"):
            n = parse_qs(u.query).get("name", [""])[0]
            return self.send({"result": [r for r in state["records"] if r["name"] == n]})
        self.send({}, 404)
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        state["writes"] += 1; state["records"].append(dict(body, id="new%d" % state["writes"])); self.send({"result": body})
    def do_PUT(self): state["writes"] += 1; self.send({}, 500)
    def do_DELETE(self): state["writes"] += 1; self.send({}, 500)
HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY

port=18765; fail=0
run() { # run NAME RECORDS_JSON EXPECT_RC EXPECT_WRITES EXPECT_PATTERN [script args...]
  local name="$1" recs="$2" rc_want="$3" w_want="$4" pat="$5"; shift 5
  echo "$recs" >"$tmp/records.json"
  python3 "$tmp/mock.py" "$port" "$tmp/records.json" & srv=$!
  for _ in $(seq 1 50); do curl -fsS "http://127.0.0.1:$port/state" >/dev/null 2>&1 && break; sleep 0.1; done
  set +e
  out="$(CF_API_TOKEN=test CF_ZONE_ID=z TARGET_IP=8.233.78.16 CF_API_BASE="http://127.0.0.1:$port" "$here/sync-dns.sh" "$@" 2>&1)"; rc=$?
  set -e
  writes="$(curl -fsS "http://127.0.0.1:$port/state" | jq .writes)"
  kill "$srv"; wait "$srv" 2>/dev/null || true
  if [ "$rc" = "$rc_want" ] && [ "$writes" = "$w_want" ] && grep -q -- "$pat" <<<"$out"; then echo "PASS $name"
  else echo "FAIL $name (rc=$rc want $rc_want, writes=$writes want $w_want)"; echo "$out"; fail=1; fi
}

empty='[]'
good='[{"id":"1","type":"A","name":"warbleoss.org","content":"8.233.78.16"},{"id":"2","type":"A","name":"www.warbleoss.org","content":"8.233.78.16"}]'
conf='[{"id":"1","type":"A","name":"warbleoss.org","content":"1.2.3.4"},{"id":"2","type":"CNAME","name":"www.warbleoss.org","content":"x.up.railway.app"}]'
mixed='[{"id":"1","type":"A","name":"warbleoss.org","content":"8.233.78.16"}]'

run "plan on empty zone writes nothing"        "$empty"  0 0 "would create warbleoss.org"
run "default (no args) is plan"                "$empty"  0 0 "mode=PLAN"
run "apply creates both missing records"       "$empty"  0 2 "created   www.warbleoss.org" --apply
run "idempotent when records already match"    "$good"   0 0 "ok        warbleoss.org" --apply
run "never overwrites conflicting records"     "$conf"   2 0 "CONFLICT  warbleoss.org" --apply
run "apply fills only the missing host"        "$mixed"  0 1 "created   www.warbleoss.org" --apply
run "plan on conflicts reports, exit 2"        "$conf"   2 0 "CONFLICT  www.warbleoss.org"

# wrong zone is refused
echo "$empty" >"$tmp/records.json"
sed -i 's/"zone": "warbleoss.org"/"zone": "frakma.io"/' "$tmp/mock.py"
python3 "$tmp/mock.py" "$port" "$tmp/records.json" & srv=$!
for _ in $(seq 1 50); do curl -fsS "http://127.0.0.1:$port/state" >/dev/null 2>&1 && break; sleep 0.1; done
set +e; CF_API_TOKEN=t CF_ZONE_ID=z TARGET_IP=8.233.78.16 CF_API_BASE="http://127.0.0.1:$port" "$here/sync-dns.sh" --apply >/dev/null 2>&1; rc=$?; set -e
w="$(curl -fsS "http://127.0.0.1:$port/state" | jq .writes)"; kill "$srv"; wait "$srv" 2>/dev/null || true
if [ "$rc" = 1 ] && [ "$w" = 0 ]; then echo "PASS wrong zone refused"; else echo "FAIL wrong zone (rc=$rc writes=$w)"; fail=1; fi

# bad input
if CF_API_TOKEN=t CF_ZONE_ID=z TARGET_IP=nope "$here/sync-dns.sh" >/dev/null 2>&1; then echo "FAIL bad IP accepted"; fail=1; else echo "PASS bad IP rejected"; fi
exit $fail
