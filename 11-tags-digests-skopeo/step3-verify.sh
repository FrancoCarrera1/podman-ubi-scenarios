#!/bin/bash
R=docker://localhost:9100/team/agent-tools; M=docker://localhost:9100/mirror/ubi-micro:latest
up=$(skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-micro:latest) \
  || { echo "could not reach registry.access.redhat.com to compare, try again"; exit 1; }
mine=$(skopeo inspect --no-tags --format '{{.Digest}}' "$M" 2>/dev/null) \
  || { echo "localhost:9100/mirror/ubi-micro:latest does not exist yet"; exit 1; }
[ "$mine" = "$up" ] || { echo "Mirror digest $mine != upstream $up (did you use skopeo copy --all?)"; exit 1; }
tags=$(skopeo list-tags "$R" | jq -r '.Tags[]' | sort | tr '\n' ' ')
[ "$tags" = "1.0.0 latest sha-3f9c2ab " ] \
  || { echo "agent-tools tags should be exactly 1.0.0 latest sha-3f9c2ab, found: $tags"; exit 1; }
d100=$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:1.0.0")
[ "$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:latest")" = "$d100" ] \
  || { echo "latest should point back at the 1.0.0 digest"; exit 1; }
echo "Mirror matches upstream ($up), 1.0.1 is gone and latest is back on 1.0.0"
