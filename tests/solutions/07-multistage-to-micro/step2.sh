#!/bin/bash
set -euo pipefail
cd /root/labs/07
# The builder stage is cached, so tagging it is instant
podman build --target builder -t localhost/hello07:builder .
podman images --filter reference='localhost/hello07' --format '{{.Repository}}:{{.Tag}}  {{.Size}}'
podman run -d --name hello07 -p 8700:8080 localhost/hello07:1.0
sleep 1
curl -s http://localhost:8700/
podman top hello07 user huser pid comm
