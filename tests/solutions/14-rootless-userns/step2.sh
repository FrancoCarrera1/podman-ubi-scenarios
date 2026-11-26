#!/bin/bash
set -euo pipefail
runuser -l student <<'AS_STUDENT'
set -e
grep student /etc/subuid
podman unshare cat /proc/self/uid_map | tee ~/labs/14/uid_map.txt
podman run -d --name lab14-u1001 --user 1001 registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman top lab14-u1001 user huser
podman top lab14-u1001 huser | tail -n 1 > ~/labs/14/uid1001.txt
podman rm -f -t 0 lab14-u1001
cat ~/labs/14/uid1001.txt
AS_STUDENT
