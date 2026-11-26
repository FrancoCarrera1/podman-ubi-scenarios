#!/bin/bash
set -euo pipefail
cat > /root/labs/05/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest

LABEL org.opencontainers.image.title="greeter" \
      org.opencontainers.image.version="1.0" \
      org.opencontainers.image.source="https://git.example.com/platform/greeter"

RUN microdnf install -y jq && microdnf clean all

WORKDIR /app
COPY --chown=1001:0 greet.sh /app/greet.sh
USER 1001
EXPOSE 8080
ENTRYPOINT ["/app/greet.sh"]
CMD ["world"]
EOF
podman build -t localhost/greeter:1.0 /root/labs/05
podman run --rm localhost/greeter:1.0
podman image inspect --format 'user={{.Config.User}} workdir={{.Config.WorkingDir}} entrypoint={{.Config.Entrypoint}} cmd={{.Config.Cmd}} ports={{.Config.ExposedPorts}}' localhost/greeter:1.0
