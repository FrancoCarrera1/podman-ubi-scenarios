#!/bin/bash
base=registry.access.redhat.com/ubi10/ubi-micro:latest
n() { podman image inspect --format '{{len .RootFS.Layers}}' "$1" 2>/dev/null; }
img=localhost/micro08:1.0
podman image exists "$img" || { echo "Image $img not found"; exit 1; }
[ "$(podman image inspect --format '{{.Config.User}}' "$img" | cut -d: -f1)" = 1001 ] \
  || { echo "$img should run as user 1001"; exit 1; }
out=$(podman run --rm "$img" 2>/dev/null)
[ "$(jq -r .network <<<"$out" 2>/dev/null)" = egress-proxy-only ] \
  || { echo "podman run --rm $img should print /etc/agent/policy.json, got: ${out:-nothing}"; exit 1; }
nb=$(n "$base")
for t in default squash; do
  podman image exists "localhost/layers08:$t" || { echo "Image localhost/layers08:$t not found"; exit 1; }
done
[ "$(n localhost/layers08:default)" -eq $((nb + 3)) ] \
  || { echo "localhost/layers08:default has $(n localhost/layers08:default) layers, expected $((nb + 3)) (base $nb + 3 RUN)"; exit 1; }
[ "$(n localhost/layers08:squash)" -eq $((nb + 1)) ] \
  || { echo "localhost/layers08:squash has $(n localhost/layers08:squash) layers, expected $((nb + 1)) (build it with --squash)"; exit 1; }
echo "micro08 carries the policy; layers08 has $((nb + 3)) layers by default and $((nb + 1)) squashed"
