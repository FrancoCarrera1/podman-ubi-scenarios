#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
for p in lab16-web lab16-agent; do podman pod rm -f -t 0 "$p" >/dev/null 2>&1; done
podman rm -f -v -t 0 lab16-httpd >/dev/null 2>&1
podman volume rm -f lab16-data lab16-config >/dev/null 2>&1
rm -rf /root/labs/16
true
podman network rm podman-default-kube-network >/dev/null 2>&1 || true
