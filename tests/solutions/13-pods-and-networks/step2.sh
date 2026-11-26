#!/bin/bash
set -euo pipefail
podman network create --internal s13-sandbox
podman run -d --name s13-agent --network s13-sandbox \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman network connect s13-sandbox s13-backend
podman network inspect s13-sandbox --format '{{.Internal}}'
podman exec s13-agent curl -s http://s13-backend:8080/
podman exec s13-agent curl -sS -m 5 https://registry.access.redhat.com/ || echo "internet: blocked"
podman exec s13-agent curl -sS -m 5 http://1.1.1.1/ || echo "raw IP: blocked"
