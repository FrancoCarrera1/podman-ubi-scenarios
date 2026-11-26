#!/bin/bash
set -euo pipefail
podman volume create hardened-workspace
podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent touch /usr/bin/backdoor || echo "good: the image is read-only"
podman exec hardened-agent touch /tmp/scratch
podman exec hardened-agent sh -c 'echo "agent was here" > /workspace/notes.txt'
podman inspect hardened-agent --format 'ReadonlyRootfs={{.HostConfig.ReadonlyRootfs}}'
