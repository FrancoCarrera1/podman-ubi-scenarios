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
# openssl is normally present; install it if a minimal host lacks it
if ! command -v openssl >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then apt-get install -y -qq openssl >/dev/null
  elif command -v dnf >/dev/null 2>&1; then dnf install -y -q openssl; fi
fi
L=/root/labs/10
mkdir -p "$L/certs" "$L/auth" "$L/image"
# The robot account's password (in Harbor you'd copy it from the UI once, at creation time)
printf '%s\n' 'Robot-CI-pass-10' > "$L/robot-ci.password"
chmod 600 "$L/robot-ci.password"
cat > "$L/image/Containerfile" <<'CF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
LABEL org.opencontainers.image.title="agent-base" \
      org.opencontainers.image.version="1.0" \
      org.opencontainers.image.vendor="platform-team"
RUN echo "agent-base 1.0" > /etc/agent-release
CMD ["cat", "/etc/agent-release"]
CF
lab_pull docker.io/library/registry:2 \
         registry.access.redhat.com/ubi10/httpd-24:latest \
         registry.access.redhat.com/ubi10/ubi-minimal:latest
lab_ready
