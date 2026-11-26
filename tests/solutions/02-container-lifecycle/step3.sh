#!/bin/bash
set -euo pipefail
podman stop ticker
podman ps -a --filter name=ticker --format '{{.Names}}\t{{.Status}}'
podman start ticker
podman restart ticker
podman exec ticker wc -l /tmp/ticks.log
podman rm -f ticker
podman run -d --name ticker --restart=always registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do echo "tick $(date +%T)" | tee -a /tmp/ticks.log; sleep 2; done'
podman exec ticker wc -l /tmp/ticks.log
podman run -d --name flaky --restart=on-failure:3 registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'echo "flaky run at $(date +%T)"; sleep 1; exit 3'
for i in $(seq 60); do
  [ "$(podman inspect --format '{{.State.Status}} {{.RestartCount}}' flaky)" = "exited 3" ] && break
  sleep 1
done
podman logs flaky
podman inspect --format '{{.RestartCount}}' flaky > /root/labs/02/flaky-restarts.txt
podman rm flaky
podman ps -a --format '{{.Names}}\t{{.Status}}'
