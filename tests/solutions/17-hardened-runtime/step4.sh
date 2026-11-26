#!/bin/bash
set -euo pipefail
podman run -d --name offline-agent \
  --network none \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:ro \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  --pids-limit 128 \
  --memory 512m \
  --cpus 1 \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec offline-agent ls /sys/class/net
podman exec offline-agent cat /workspace/notes.txt
podman exec offline-agent curl -sS --max-time 5 https://registry.access.redhat.com/v2/ || echo "good: no network"
podman exec hardened-agent curl -sS --max-time 10 -o /dev/null -w 'hardened-agent (default network): HTTP %{http_code}\n' https://registry.access.redhat.com/v2/
