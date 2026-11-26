#!/bin/bash
set -euo pipefail
podman build -t localhost:9000/team/agent-base:1.0 /root/labs/10/image
podman push localhost:9000/team/agent-base:1.0
podman rmi localhost:9000/team/agent-base:1.0
podman pull localhost:9000/team/agent-base:1.0
podman run --rm localhost:9000/team/agent-base:1.0
skopeo inspect --no-tags --creds "robot-ci:$(cat /root/labs/10/robot-ci.password)" \
  --format '{{.Digest}} {{index .Labels "org.opencontainers.image.title"}}' \
  docker://localhost:9000/team/agent-base:1.0
skopeo inspect --no-tags --no-creds docker://localhost:9000/team/agent-base:1.0 || echo "anonymous pull refused, as it should be"
