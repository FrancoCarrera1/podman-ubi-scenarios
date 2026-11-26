#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
for c in $(podman ps -aq --filter ancestor=registry.access.redhat.com/ubi10/ubi-minimal:latest); do podman rm -f -v "$c"; done
podman rmi -f registry.access.redhat.com/ubi10/ubi registry.access.redhat.com/ubi10/ubi-minimal \
  registry.access.redhat.com/ubi10/ubi-micro registry.access.redhat.com/ubi10/ubi-init >/dev/null 2>&1
rm -rf /root/labs/01
true
