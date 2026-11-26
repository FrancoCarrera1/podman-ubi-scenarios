#!/bin/bash
set -euo pipefail
podman exec sandboxed-agent curl -sS -o /dev/null https://api.github.com/ || echo "before: refused"

cat >> /root/labs/18/proxy/allowlist/domains.txt <<'EOF'
# GitHub REST API (read issues and PRs)
api.github.com
EOF
podman exec egress-proxy squid -k reconfigure
sleep 2

podman exec sandboxed-agent curl -sS -o /dev/null -w 'after: CONNECT %{http_connect}, HTTP %{http_code}\n' https://api.github.com/
podman ps --filter name=egress-proxy --format '{{.Names}} up {{.RunningFor}}'
