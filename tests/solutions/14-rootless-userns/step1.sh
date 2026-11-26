#!/bin/bash
set -euo pipefail
runuser -l student <<'AS_STUDENT'
set -e
podman run -d --name lab14-sleeper registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman top lab14-sleeper user huser pid
ps -o user,pid,cmd -p "$(podman inspect --format '{{.State.Pid}}' lab14-sleeper)"
podman top lab14-sleeper huser | tail -n 1 > ~/labs/14/huser.txt
cat ~/labs/14/huser.txt
AS_STUDENT
