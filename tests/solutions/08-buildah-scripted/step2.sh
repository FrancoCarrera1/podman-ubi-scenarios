#!/bin/bash
set -euo pipefail
buildah config \
  --label org.opencontainers.image.title=tools08 \
  --label org.opencontainers.image.version=1.0 \
  --env AGENT_MODE=sandbox \
  --user 1001 \
  --workingdir /tmp \
  --port 8080 \
  --entrypoint '["/usr/local/bin/agent-check"]' \
  --cmd '' \
  tools08
buildah commit --rm tools08 localhost/tools08:1.0
buildah inspect --type image --format '{{.OCIv1.Config.User}} {{.OCIv1.Config.Entrypoint}}' localhost/tools08:1.0
podman image inspect --format '{{json .Config.Labels}}' localhost/tools08:1.0 | jq
podman run --rm localhost/tools08:1.0
