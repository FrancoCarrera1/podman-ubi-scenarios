#!/bin/bash
set -euo pipefail
podman run -d --name bind04 \
  -v /root/labs/04/config:/config:ro,Z \
  -v /root/labs/04/out:/out:Z \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec bind04 cp /config/agent.conf /out/seen.txt
ls -l /root/labs/04/out/
podman exec bind04 touch /config/hacked 2> /root/labs/04/ro-proof.txt || true
cat /root/labs/04/ro-proof.txt
ls -Z /root/labs/04
