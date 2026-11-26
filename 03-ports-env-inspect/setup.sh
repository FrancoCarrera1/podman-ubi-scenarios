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
mkdir -p /root/labs/03
cat > /root/labs/03/index.html <<'HTML'
<!doctype html>
<title>web03</title>
<h1>Hello from web03 (UBI 10 httpd-24)</h1>
HTML
cat > /root/labs/03/app.env <<'ENV'
# settings for the sandbox app: KEY=value, no quotes, no export
APP_MODE=sandbox
APP_LOG_LEVEL=debug
ENV
lab_pull registry.access.redhat.com/ubi10/httpd-24 registry.access.redhat.com/ubi10/ubi-minimal
lab_ready
