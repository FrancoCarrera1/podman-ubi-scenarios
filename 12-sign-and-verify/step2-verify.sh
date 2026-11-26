#!/bin/bash
R=docker://localhost:9200/team/agent-sandbox
[ "$(podman inspect -f '{{.State.Running}}' s12-registry 2>/dev/null)" = true ] \
  || { echo "Container s12-registry is not running"; exit 1; }
tags=$(curl -sf http://localhost:9200/v2/team/agent-sandbox/tags/list | jq -r '.tags[]?') \
  || { echo "No team/agent-sandbox repository in localhost:9200 yet"; exit 1; }
for t in 1.0 dev-unsigned; do
  grep -qx "$t" <<<"$tags" || { echo "Tag $t is missing in localhost:9200/team/agent-sandbox"; exit 1; }
done
d=$(skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' "$R:1.0")
grep -qx "${d/:/-}.sig" <<<"$tags" \
  || { echo "No signature (${d/:/-}.sig) for :1.0: push it with --sign-by-sigstore-private-key"; exit 1; }
u=$(skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' "$R:dev-unsigned")
[ "$u" != "$d" ] || { echo "dev-unsigned must be a different image (build it with --build-arg VARIANT=dev)"; exit 1; }
if grep -qx "${u/:/-}.sig" <<<"$tags"; then echo "dev-unsigned was signed too; push it without signing"; exit 1; fi
echo "1.0 is signed (${d/:/-}.sig), dev-unsigned is not"
