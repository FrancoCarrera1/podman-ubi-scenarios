#!/bin/bash
R=docker://localhost:9100/team/agent-tools
[ "$(podman inspect -f '{{.State.Running}}' s11-registry 2>/dev/null)" = true ] \
  || { echo "Container s11-registry is not running"; exit 1; }
tags=$(skopeo list-tags --tls-verify=false "$R" 2>/dev/null | jq -r '.Tags[]') \
  || { echo "No team/agent-tools repository in localhost:9100 yet"; exit 1; }
for t in 1.0.0 sha-3f9c2ab latest; do
  grep -qx "$t" <<<"$tags" || { echo "Tag $t is missing in localhost:9100/team/agent-tools"; exit 1; }
done
d=(); for t in 1.0.0 sha-3f9c2ab latest; do
  d+=("$(skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' "$R:$t")")
done
[ "${d[0]}" = "${d[1]}" ] && [ "${d[0]}" = "${d[2]}" ] \
  || { echo "1.0.0, sha-3f9c2ab and latest should all point at the same digest"; exit 1; }
[ "$(skopeo inspect --no-tags --tls-verify=false --format '{{index .Labels "org.opencontainers.image.version"}}' "$R:1.0.0")" = 1.0.0 ] \
  || { echo "1.0.0 was not built with --build-arg VERSION=1.0.0"; exit 1; }
echo "Three tags, one digest: ${d[0]}"
