#!/bin/bash
set -euo pipefail
cd /root/labs/09
cat Containerfile
podman build --platform linux/amd64,linux/arm64 --manifest localhost/hello09:1.0 .
podman manifest inspect localhost/hello09:1.0 | jq '.manifests[] | {platform, digest}'
