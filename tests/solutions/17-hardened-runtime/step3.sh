#!/bin/bash
set -euo pipefail
podman rm -f -t 0 hardened-agent

podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:U \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  --pids-limit 128 \
  --memory 512m \
  --cpus 1 \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent sh -c 'cd /sys/fs/cgroup && grep . pids.max memory.max cpu.max'
podman stats --no-stream hardened-agent
