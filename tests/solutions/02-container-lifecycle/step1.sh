#!/bin/bash
set -euo pipefail
podman run -d --name ticker registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do echo "tick $(date +%T)" | tee -a /tmp/ticks.log; sleep 2; done'
sleep 12
podman logs --tail 3 ticker
podman logs --since 10s ticker
timeout 5 podman logs -f ticker || true
podman logs --tail 5 ticker > /root/labs/02/last5.log
podman ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}'
