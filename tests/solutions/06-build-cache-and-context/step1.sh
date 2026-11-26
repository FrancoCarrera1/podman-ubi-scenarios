#!/bin/bash
set -euo pipefail
cd /root/labs/06/app
# 1. See the leak: build as-is and list what landed in the image
podman build -q -t localhost/app06:leaky .
podman run --rm --entrypoint ls localhost/app06:leaky -A /opt/app-root/src
podman rmi localhost/app06:leaky
# 2. Exclude secrets, VCS data and build files from the context
cat > .containerignore <<'IGN'
.git
.env
*.env
__pycache__/
*.pyc
Containerfile
.containerignore
IGN
podman build -t localhost/app06:ctx .
podman run --rm --entrypoint ls localhost/app06:ctx -A /opt/app-root/src
