#!/bin/bash
set -euo pipefail
skopeo copy --all --remove-signatures \
  docker://registry.access.redhat.com/ubi10/ubi-micro:latest \
  docker://localhost:9100/mirror/ubi-micro:latest
skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-micro:latest
skopeo inspect --no-tags --format '{{.Digest}}' docker://localhost:9100/mirror/ubi-micro:latest
skopeo list-tags docker://localhost:9100/mirror/ubi-micro
skopeo delete docker://localhost:9100/team/agent-tools:1.0.1
skopeo list-tags docker://localhost:9100/team/agent-tools
skopeo copy "docker://localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)" \
  docker://localhost:9100/team/agent-tools:latest
skopeo list-tags docker://localhost:9100/team/agent-tools
