#!/bin/bash
set -euo pipefail
podman run -d --name s12-registry -p 9200:5000 docker.io/library/registry:2
podman build -t localhost:9200/team/agent-sandbox:1.0 /root/labs/12/image
curl -s -o /dev/null -m 2 --retry 15 --retry-all-errors --retry-delay 1 http://localhost:9200/v2/
podman push --tls-verify=false \
  --sign-by-sigstore-private-key /root/labs/12/keys/lab12.private \
  --sign-passphrase-file /root/labs/12/keys/passphrase \
  localhost:9200/team/agent-sandbox:1.0
podman build --build-arg VARIANT=dev -t localhost:9200/team/agent-sandbox:dev-unsigned /root/labs/12/image
podman push --tls-verify=false localhost:9200/team/agent-sandbox:dev-unsigned
curl -s http://localhost:9200/v2/team/agent-sandbox/tags/list | jq
skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' docker://localhost:9200/team/agent-sandbox:1.0
