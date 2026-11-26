#!/bin/bash
set -uo pipefail
# >>> bootstrap (managed by tools/sync-common.sh -- edit _common/bootstrap.sh, not this copy)
export DEBIAN_FRONTEND=noninteractive
_lab_need=0
for _b in podman skopeo buildah jq curl; do command -v "$_b" >/dev/null 2>&1 || _lab_need=1; done
if [ "$_lab_need" = 1 ]; then
  echo "Installing podman toolchain..."
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq && apt-get install -y -qq podman skopeo buildah jq curl uidmap >/dev/null
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q podman skopeo buildah jq curl
  fi
fi
# lab_pull IMAGE...   pull images that are not already present (quietly)
lab_pull() { for _i in "$@"; do podman image exists "$_i" || podman pull -q "$_i" >/dev/null; done; }
# lab_ready           signal the Killercoda foreground script that setup finished
lab_ready() { touch /tmp/.lab-ready; echo "Lab ready."; }
rm -f /tmp/.lab-ready
# <<< bootstrap
L=/root/labs/12
S=/var/lib/lab12          # what this lab must restore on reset (outside the lab dir on purpose)
mkdir -p "$L/keys" "$L/image"
chmod 700 "$L/keys"
cat > "$L/image/Containerfile" <<'CF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
ARG VARIANT=release
LABEL org.opencontainers.image.title="agent-sandbox" \
      io.example.variant="${VARIANT}"
RUN echo "agent-sandbox ${VARIANT}" > /etc/agent-release
CMD ["cat", "/etc/agent-release"]
CF
if [ ! -d "$S" ]; then
  mkdir -p "$S"
  # policy.json: back it up byte for byte. Some hosts (Fedora CoreOS) only ship
  # /usr/share/containers/policy.json; then start /etc from that and delete it on reset.
  if [ -f /etc/containers/policy.json ]; then
    cp -p /etc/containers/policy.json "$S/policy.json.orig"
  else
    mkdir -p /etc/containers; touch "$S/policy.created"
    if [ -f /usr/share/containers/policy.json ]; then cp /usr/share/containers/policy.json /etc/containers/policy.json
    else printf '{\n    "default": [{"type": "insecureAcceptAnything"}]\n}\n' > /etc/containers/policy.json; fi
  fi
  cp /etc/containers/policy.json "$S/policy.start"
  # registries.d: if /etc has none, seed it with the vendor files so nothing changes for other registries
  if [ ! -d /etc/containers/registries.d ]; then
    touch "$S/registries.d.created"; mkdir -p /etc/containers/registries.d
    cp /usr/share/containers/registries.d/*.yaml /etc/containers/registries.d/ 2>/dev/null
  fi
  for d in /etc/pki /etc/pki/containers; do [ -d "$d" ] || echo "$d" >> "$S/dirs.created"; done
fi
lab_pull docker.io/library/registry:2 registry.access.redhat.com/ubi10/ubi-minimal:latest
lab_ready
