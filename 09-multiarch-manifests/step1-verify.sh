#!/bin/bash
m=localhost/hello09:1.0
podman manifest exists "$m" 2>/dev/null || { echo "Manifest list $m not found (podman build --platform ... --manifest $m)"; exit 1; }
plats=$(podman manifest inspect "$m" | jq -r '.manifests[] | "\(.platform.os)/\(.platform.architecture)"' | sort -u)
for p in linux/amd64 linux/arm64; do
  grep -qx "$p" <<<"$plats" || { echo "$m has no $p entry (has: $(echo $plats))"; exit 1; }
done
echo "$m lists linux/amd64 and linux/arm64"
