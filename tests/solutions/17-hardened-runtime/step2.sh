#!/bin/bash
set -euo pipefail
podman exec hardened-agent grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
podman rm -f -t 0 hardened-agent

podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:U \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
podman exec hardened-agent sh -c 'id; cat /workspace/notes.txt; echo more >> /workspace/notes.txt'
podman inspect hardened-agent --format 'user={{.Config.User}} caps={{.EffectiveCaps}}'
