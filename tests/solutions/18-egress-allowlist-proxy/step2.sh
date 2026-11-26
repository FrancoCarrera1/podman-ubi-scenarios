#!/bin/bash
set -euo pipefail
podman network create --internal sandbox-internal
podman network create sandbox-egress

podman run -d --name egress-proxy \
  --network sandbox-egress \
  --network sandbox-internal \
  --read-only --cap-drop=ALL --security-opt no-new-privileges \
  -v /root/labs/18/proxy/allowlist:/etc/squid/allowlist:ro,Z \
  localhost/egress-proxy:1.0

sleep 3
podman exec egress-proxy curl -sS -o /dev/null -w 'redhat.com via proxy: HTTP %{http_code}\n' \
  -x http://127.0.0.1:3128 https://registry.access.redhat.com/v2/
podman exec egress-proxy curl -sS -o /dev/null -w 'example.com via proxy: CONNECT %{http_connect}\n' \
  -x http://127.0.0.1:3128 https://example.com/ || true
podman logs --tail 2 egress-proxy
