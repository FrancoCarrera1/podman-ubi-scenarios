#!/bin/bash
set -euo pipefail
cd /root/labs/06/app
# Build args and labels go LAST: a new version must not invalidate the pip layer
cat >> Containerfile <<'CF'
ARG VERSION=dev
LABEL org.opencontainers.image.title="app06" \
      org.opencontainers.image.version="${VERSION}"
ENV APP_VERSION=${VERSION}
CF
podman build --build-arg VERSION=1.4.2 -t localhost/app06:1.4.2 .
podman image inspect --format '{{index .Labels "org.opencontainers.image.version"}}' localhost/app06:1.4.2
podman history localhost/app06:1.4.2 > /root/labs/06/history.txt
cat /root/labs/06/history.txt
podman run -d --name app06 -p 8600:8080 localhost/app06:1.4.2
sleep 3
curl -s http://localhost:8600/
