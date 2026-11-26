#!/bin/bash
ref=docker://localhost:8900/team/hello09:1.0
[ "$(podman inspect --format '{{.State.Running}}' registry09 2>/dev/null)" = true ] \
  || { echo "Container registry09 is not running"; exit 1; }
raw=$(skopeo inspect --no-tags --raw --tls-verify=false "$ref" 2>/dev/null) \
  || { echo "Nothing at ${ref#docker://} yet: push the manifest list"; exit 1; }
plats=$(jq -r '.manifests[]? | "\(.platform.os)/\(.platform.architecture)"' <<<"$raw" | sort -u)
for p in linux/amd64 linux/arm64; do
  grep -qx "$p" <<<"$plats" || { echo "The registry has no manifest list with $p at ${ref#docker://} (pushed a single image?)"; exit 1; }
done
# --all: every referenced image must be there too
for d in $(jq -r '.manifests[].digest' <<<"$raw"); do
  skopeo inspect --no-tags --raw --tls-verify=false "docker://localhost:8900/team/hello09@$d" >/dev/null 2>&1 \
    || { echo "Image $d listed in the manifest is missing from the registry: push with --all"; exit 1; }
done
echo "The registry serves a manifest list with linux/amd64 and linux/arm64, and every image behind it"
