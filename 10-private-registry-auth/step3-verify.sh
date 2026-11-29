#!/bin/bash
L=/root/labs/10; ref=docker://localhost:9000/team/agent-base:1.0
creds="robot-ci:$(cat "$L/robot-ci.password" 2>/dev/null)"
j=$(skopeo inspect --no-tags --creds "$creds" "$ref" 2>/dev/null) \
  || { echo "localhost:9000/team/agent-base:1.0 is not in the registry yet (podman push)"; exit 1; }
[ "$(jq -r '.Labels["org.opencontainers.image.title"]' <<<"$j")" = agent-base ] \
  || { echo "The pushed image is not the one built from /root/labs/10/image/Containerfile"; exit 1; }
jq -r '.Labels["com.redhat.component"] // ""' <<<"$j" | grep -qE '^ubi(10|9)-' \
  || { echo "The pushed image is not based on a UBI 10 image"; exit 1; }
if skopeo inspect --no-tags --no-creds "$ref" >/dev/null 2>&1; then
  echo "Anonymous access to the image works; the registry should require auth"; exit 1
fi
podman image exists localhost:9000/team/agent-base:1.0 \
  || { echo "Pull localhost:9000/team/agent-base:1.0 back after deleting the local copy"; exit 1; }
echo "team/agent-base:1.0 is in the registry, readable with robot-ci credentials only"
