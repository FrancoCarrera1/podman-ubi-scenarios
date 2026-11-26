#!/bin/bash
set -euo pipefail
cd /root/labs/16
podman kube play agent-stack.yaml || echo "play failed: read the error above"
sed -i -e 's#ubi10/ubi-minmal#ubi10/ubi-minimal#' -e 's#containerPort: 80$#containerPort: 8080#' agent-stack.yaml
podman kube play --replace agent-stack.yaml
for _ in $(seq 1 30); do podman logs lab16-agent-probe 2>/dev/null | grep -Eqx '200|403' && break; sleep 1; done
podman logs lab16-agent-probe
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9690/
