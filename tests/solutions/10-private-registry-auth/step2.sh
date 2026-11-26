#!/bin/bash
set -euo pipefail
podman run -d --name s10-registry -p 9000:5000 \
  -v /root/labs/10/certs:/certs:ro,Z \
  -v /root/labs/10/auth:/auth:ro,Z \
  -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/server.crt \
  -e REGISTRY_HTTP_TLS_KEY=/certs/server.key \
  -e REGISTRY_AUTH=htpasswd \
  -e REGISTRY_AUTH_HTPASSWD_REALM="Lab10 Registry" \
  -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
  docker.io/library/registry:2
mkdir -p /etc/containers/certs.d/localhost:9000
cp /root/labs/10/certs/ca.crt /etc/containers/certs.d/localhost:9000/ca.crt
curl -s -o /dev/null -w '%{http_code}\n' -m 2 --retry 15 --retry-all-errors --retry-delay 1 \
  --cacert /root/labs/10/certs/ca.crt https://localhost:9000/v2/
podman login --username robot-ci --password-stdin localhost:9000 < /root/labs/10/robot-ci.password
podman login --get-login localhost:9000
ls -l /run/containers/0/auth.json "${XDG_RUNTIME_DIR:-/nonexistent}/containers/auth.json" 2>/dev/null || true
