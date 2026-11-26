#!/bin/bash
set -euo pipefail
cat > /root/labs/05/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest

LABEL org.opencontainers.image.title="greeter" \
      org.opencontainers.image.version="1.0" \
      org.opencontainers.image.source="https://git.example.com/platform/greeter"

RUN microdnf install -y jq && microdnf clean all
EOF
podman build -t localhost/greeter:1.0 /root/labs/05
podman run --rm localhost/greeter:1.0 jq --version
podman image inspect --format '{{json .Labels}}' localhost/greeter:1.0 | jq
