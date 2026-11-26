#!/bin/bash
set -euo pipefail
cd /root/labs/07
cat > Containerfile <<'CF'
# ---- build stage: full Go toolchain, runs as uid 1001 in /opt/app-root/src
FROM registry.access.redhat.com/ubi10/go-toolset AS builder
COPY go.mod ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o hello07 .

# ---- runtime stage: no compiler, no package manager, not root
FROM registry.access.redhat.com/ubi10/ubi-micro
COPY --from=builder /opt/app-root/src/hello07 /usr/local/bin/hello07
USER 1001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/hello07"]
CF
podman build -t localhost/hello07:1.0 .
podman image inspect --format 'user={{.Config.User}} entrypoint={{.Config.Entrypoint}}' localhost/hello07:1.0
