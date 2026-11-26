#!/bin/bash
set -euo pipefail
ref=docker://localhost:8900/team/hello09:1.0
for arch in amd64 arm64; do
  skopeo inspect --no-tags --tls-verify=false --override-os linux --override-arch "$arch" \
    --format "$arch: {{.Architecture}} {{.Digest}}" "$ref"
done
: > /root/labs/09/runs.txt
for p in linux/amd64 linux/arm64; do
  podman run --rm --tls-verify=false --pull=always --platform "$p" localhost:8900/team/hello09:1.0 \
    | tee -a /root/labs/09/runs.txt
done
