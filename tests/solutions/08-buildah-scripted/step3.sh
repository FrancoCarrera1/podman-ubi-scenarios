#!/bin/bash
set -euo pipefail
# 1. ubi-micro has no package manager: write into its root filesystem from the host
buildah from --name micro08 registry.access.redhat.com/ubi10/ubi-micro
mnt=$(buildah mount micro08)
echo "rootfs of micro08 is at $mnt"
install -d -m 0755 "$mnt/etc/agent"
install -m 0644 /root/labs/08/policy.json "$mnt/etc/agent/policy.json"
buildah umount micro08
buildah config --user 1001 --cmd '["cat", "/etc/agent/policy.json"]' \
  --label org.opencontainers.image.title=micro08 micro08
buildah commit --rm micro08 localhost/micro08:1.0
podman run --rm localhost/micro08:1.0
# 2. Layer counts: one layer per RUN by default, one new layer with --squash
cd /root/labs/08/layers
podman build -t localhost/layers08:default .
podman build --squash -t localhost/layers08:squash .
podman image inspect --format '{{len .RootFS.Layers}} layers' \
  registry.access.redhat.com/ubi10/ubi-micro localhost/layers08:default localhost/layers08:squash localhost/micro08:1.0
