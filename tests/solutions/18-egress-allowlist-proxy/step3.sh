#!/bin/bash
set -euo pipefail
P=http://egress-proxy:3128
podman run -d --name sandboxed-agent \
  --network sandbox-internal \
  -e HTTPS_PROXY=$P -e https_proxy=$P -e HTTP_PROXY=$P -e http_proxy=$P \
  -e NO_PROXY=localhost,127.0.0.1 -e no_proxy=localhost,127.0.0.1 \
  --read-only --user 1000:1000 --cap-drop=ALL --security-opt no-new-privileges \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec sandboxed-agent curl -sS -o /dev/null -w 'allowed: HTTP %{http_code}\n' https://registry.access.redhat.com/v2/
podman exec sandboxed-agent curl -sS -o /dev/null -w 'denied:  CONNECT %{http_connect}\n' https://example.com/ || true
podman exec sandboxed-agent curl -sS --max-time 5 --noproxy '*' https://registry.access.redhat.com/v2/ || echo "bypass:  blocked"
podman logs egress-proxy 2>/dev/null | grep -E 'TCP_(TUNNEL|DENIED)' | tail -3
