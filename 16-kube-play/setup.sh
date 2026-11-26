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
mkdir -p /root/labs/16
# A two-container "agent stack" with two deliberate bugs for step 3.
cat > /root/labs/16/agent-stack.yaml <<'YAML'
# Lab 16: a web container plus a probe sidecar that checks it every 5 seconds.
# Containers in a pod share one network namespace, so the probe reaches the web
# container on localhost.
apiVersion: v1
kind: Pod
metadata:
  name: lab16-agent
  labels:
    app: lab16-agent
spec:
  containers:
  - name: web
    image: registry.access.redhat.com/ubi10/httpd-24:latest
    ports:
    - containerPort: 80
      hostPort: 9690
  - name: probe
    image: registry.access.redhat.com/ubi10/ubi-minmal:latest
    command:
    - sh
    - -c
    - while true; do curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/; sleep 5; done
YAML
lab_pull registry.access.redhat.com/ubi10/httpd-24:latest registry.access.redhat.com/ubi10/ubi-minimal:latest
lab_ready
