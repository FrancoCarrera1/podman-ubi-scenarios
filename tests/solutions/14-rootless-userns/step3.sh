#!/bin/bash
set -euo pipefail
runuser -l student <<'AS_STUDENT'
set -e
podman run --rm -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal ls -ln /data
podman run --rm --user 1001 -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal \
  touch /data/as-1001.txt || echo "denied, as expected: UID 1001 is a subuid on the host"
podman run --rm --userns=keep-id -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'id; id -u > /data/from-container.txt'
ls -ln ~/labs/14/shared
AS_STUDENT
