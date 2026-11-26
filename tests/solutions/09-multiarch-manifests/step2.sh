#!/bin/bash
set -euo pipefail
podman run -d --name registry09 -p 8900:5000 docker.io/library/registry:2
sleep 2
podman manifest push --all --tls-verify=false localhost/hello09:1.0 docker://localhost:8900/team/hello09:1.0
skopeo inspect --no-tags --raw --tls-verify=false docker://localhost:8900/team/hello09:1.0 | jq
