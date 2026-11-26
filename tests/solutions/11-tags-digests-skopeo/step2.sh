#!/bin/bash
set -euo pipefail
mkdir -p /etc/containers/registries.conf.d
cat > /etc/containers/registries.conf.d/50-lab11-insecure.conf <<'EOF'
[[registry]]
location = "localhost:9100"
insecure = true
EOF
podman info --format '{{json .Registries}}' | jq '.["localhost:9100"]'
skopeo inspect --no-tags --format '{{.Digest}}' \
  docker://localhost:9100/team/agent-tools:1.0.0 > /root/labs/11/agent-tools-1.0.0.digest
podman run --rm "localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)"
podman build --build-arg VERSION=1.0.1 \
  -t localhost:9100/team/agent-tools:1.0.1 \
  -t localhost:9100/team/agent-tools:sha-8d41e07 \
  -t localhost:9100/team/agent-tools:latest /root/labs/11/image
for t in 1.0.1 sha-8d41e07 latest; do podman push localhost:9100/team/agent-tools:$t; done
skopeo inspect --no-tags --format '{{.Digest}}' docker://localhost:9100/team/agent-tools:latest
podman run --rm localhost:9100/team/agent-tools:latest
podman run --rm "localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)"
