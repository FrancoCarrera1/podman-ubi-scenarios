#!/bin/bash
set -euo pipefail
cat > /root/labs/19/agent/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal

# Off by default: CI builds stay fast and need no npm egress.
# Turn on with: podman build --build-arg INSTALL_AGENT_CLIS=true ...
ARG INSTALL_AGENT_CLIS=false

LABEL org.opencontainers.image.title="agent-sandbox" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.description="Sandbox for AI coding agents: UBI 10, Node.js, git, jq, non-root" \
      org.opencontainers.image.source="https://git.example.com/platform/agent-sandbox"

RUN microdnf install -y --nodocs nodejs nodejs-npm git-core jq shadow-utils \
 && useradd --uid 1000 --create-home agent \
 && mkdir -p /workspace && chown agent:agent /workspace \
 && microdnf clean all

RUN if [ "$INSTALL_AGENT_CLIS" = "true" ]; then \
      npm install -g @anthropic-ai/claude-code @openai/codex && npm cache clean --force; \
    fi

USER agent
WORKDIR /workspace
ENTRYPOINT ["sleep", "infinity"]
EOF

podman build -t localhost:9900/sandbox/agent-sandbox:1.0.0 /root/labs/19/agent
podman run --rm --entrypoint sh localhost:9900/sandbox/agent-sandbox:1.0.0 \
  -c 'id; node --version; npm --version; git --version; jq --version; ls -ld /workspace'
