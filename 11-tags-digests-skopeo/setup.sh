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
# UBI 10 is built for x86-64-v3 (AVX2 etc.). On an older or masked x86 CPU every UBI 10
# binary dies with "Fatal glibc error: CPU does not support x86-64-v3": say so up front.
rm -f /tmp/.lab-cpu-warning
if [ "$(uname -m)" = x86_64 ]; then
  for _f in avx2 bmi2 fma movbe; do
    grep -qw "$_f" /proc/cpuinfo || { cat > /tmp/.lab-cpu-warning <<'W'
WARNING: this machine's CPU does not support x86-64-v3 (no AVX2/BMI2/FMA/MOVBE).
UBI 10 images will fail with "Fatal glibc error: CPU does not support x86-64-v3".
Use a newer host (Haswell or later; on a VM, set the CPU type to "host"), or run on Apple Silicon.
W
      cat /tmp/.lab-cpu-warning >&2; break; }
  done
fi
# lab_pull IMAGE...   pull images that are not already present (quietly)
lab_pull() { for _i in "$@"; do podman image exists "$_i" || podman pull -q "$_i" >/dev/null; done; }
# lab_ready           signal the Killercoda foreground script that setup finished
lab_ready() { touch /tmp/.lab-ready; echo "Lab ready."; }
rm -f /tmp/.lab-ready
# <<< bootstrap
L=/root/labs/11
mkdir -p "$L/image"
cat > "$L/image/Containerfile" <<'CF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
ARG VERSION=dev
LABEL org.opencontainers.image.title="agent-tools" \
      org.opencontainers.image.version="${VERSION}"
RUN echo "agent-tools ${VERSION}" > /etc/agent-release
CMD ["cat", "/etc/agent-release"]
CF
# Pretend git history: the commit each release was built from
cat > "$L/releases.txt" <<'TXT'
1.0.0  3f9c2ab
1.0.1  8d41e07
TXT
lab_pull docker.io/library/registry:2 registry.access.redhat.com/ubi10/ubi-minimal:latest
lab_ready
