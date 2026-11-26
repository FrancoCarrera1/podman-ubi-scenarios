#!/bin/bash
set -euo pipefail
podman run -d --name s11-registry -p 9100:5000 \
  -e REGISTRY_STORAGE_DELETE_ENABLED=true docker.io/library/registry:2
podman build --build-arg VERSION=1.0.0 \
  -t localhost:9100/team/agent-tools:1.0.0 \
  -t localhost:9100/team/agent-tools:sha-3f9c2ab \
  -t localhost:9100/team/agent-tools:latest /root/labs/11/image
curl -s -o /dev/null -m 2 --retry 15 --retry-all-errors --retry-delay 1 http://localhost:9100/v2/
for t in 1.0.0 sha-3f9c2ab latest; do
  podman push --tls-verify=false localhost:9100/team/agent-tools:$t
done
skopeo list-tags --tls-verify=false docker://localhost:9100/team/agent-tools
for t in 1.0.0 sha-3f9c2ab latest; do
  echo "$t $(skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' docker://localhost:9100/team/agent-tools:$t)"
done
