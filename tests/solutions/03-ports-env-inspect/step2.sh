#!/bin/bash
set -euo pipefail
cat /root/labs/03/app.env
podman run -d --name cfg03 \
  --env-file /root/labs/03/app.env \
  -e APP_OWNER=platform-team \
  -e APP_LOG_LEVEL=info \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec cfg03 printenv APP_MODE APP_OWNER APP_LOG_LEVEL
