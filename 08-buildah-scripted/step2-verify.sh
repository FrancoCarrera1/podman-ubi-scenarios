#!/bin/bash
img=localhost/tools08:1.0
podman image exists "$img" || { echo "Image $img not found: buildah commit tools08 $img"; exit 1; }
cfg=$(podman image inspect --format '{{json .Config}}' "$img")
q() { jq -r "$1" <<<"$cfg"; }
[ "$(q '.Labels["org.opencontainers.image.title"]')" = tools08 ] || { echo "Label org.opencontainers.image.title=tools08 missing"; exit 1; }
[ "$(q '.Labels["org.opencontainers.image.version"]')" = 1.0 ] || { echo "Label org.opencontainers.image.version=1.0 missing"; exit 1; }
q '.Env[]' | grep -qx 'AGENT_MODE=sandbox' || { echo "ENV AGENT_MODE=sandbox missing"; exit 1; }
[ "$(q '.User' | cut -d: -f1)" = 1001 ] || { echo "User is '$(q .User)', expected 1001"; exit 1; }
[ "$(q '.WorkingDir')" = /tmp ] || { echo "Working directory is '$(q .WorkingDir)', expected /tmp"; exit 1; }
q '.ExposedPorts // {} | keys[]' | grep -q '^8080' || { echo "Port 8080 is not exposed"; exit 1; }
[ "$(q '.Entrypoint | join(" ")')" = /usr/local/bin/agent-check ] || { echo "Entrypoint should be [\"/usr/local/bin/agent-check\"]"; exit 1; }
[ -z "$(q '(.Cmd // []) | join(" ")')" ] || { echo "CMD still set to '$(q '.Cmd|join(" ")')': clear it with --cmd ''"; exit 1; }
out=$(podman run --rm "$img" 2>/dev/null)
[ "$(jq -r '"\(.uid) \(.mode)"' <<<"$out" 2>/dev/null)" = "1001 sandbox" ] \
  || { echo "podman run --rm $img should report uid 1001 and mode sandbox, got: $out"; exit 1; }
echo "$img is configured and runs agent-check as uid 1001"
