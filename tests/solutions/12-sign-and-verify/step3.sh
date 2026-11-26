#!/bin/bash
set -euo pipefail
mkdir -p /etc/pki/containers
cp /root/labs/12/keys/lab12.pub /etc/pki/containers/lab12.pub
jq '.transports.docker["localhost:9200"] = [{"type": "sigstoreSigned", "keyPath": "/etc/pki/containers/lab12.pub"}]' \
  /etc/containers/policy.json > /root/labs/12/policy.json.new
cp /root/labs/12/policy.json.new /etc/containers/policy.json
jq '.transports.docker["localhost:9200"]' /etc/containers/policy.json
podman rmi localhost:9200/team/agent-sandbox:1.0 localhost:9200/team/agent-sandbox:dev-unsigned
podman pull --tls-verify=false localhost:9200/team/agent-sandbox:1.0
if podman pull --tls-verify=false localhost:9200/team/agent-sandbox:dev-unsigned; then
  echo "unsigned image was accepted: check policy.json"; exit 1
else
  echo "unsigned image rejected, as intended"
fi
