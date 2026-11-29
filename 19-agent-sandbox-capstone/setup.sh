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
# UBI 10 is built for x86-64-v3 (AVX2 etc.). On an older or masked x86 CPU (some Killercoda
# hosts) every UBI 10 binary dies with "Fatal glibc error: CPU does not support x86-64-v3".
# There, transparently serve every ubi10/* name from the matching ubi9/* image (x86-64-v2).
_lab_ubi9=/etc/containers/registries.conf.d/00-lab-ubi9-fallback.conf
_lab_old_cpu=0
if [ "$(uname -m)" = x86_64 ]; then
  for _f in avx2 bmi2 fma movbe; do grep -qw "$_f" /proc/cpuinfo || _lab_old_cpu=1; done
fi
if [ "$_lab_old_cpu" = 1 ] || [ "${LAB_FORCE_UBI9:-0}" = 1 ]; then
  mkdir -p "${_lab_ubi9%/*}"
  printf '[[registry]]\nprefix = "registry.access.redhat.com/ubi10"\nlocation = "registry.access.redhat.com/ubi9"\n' > "$_lab_ubi9"
  cat > /tmp/.lab-cpu-warning <<'W'
NOTE: this machine's CPU predates x86-64-v3, which UBI 10 requires.
Podman now pulls the matching UBI 9 image whenever you ask for a ubi10/* one
(see /etc/containers/registries.conf.d/00-lab-ubi9-fallback.conf).
Type the commands as written. Output will say RHEL 9 instead of 10, and the checks accept both.
W
  cat /tmp/.lab-cpu-warning >&2
else
  rm -f "$_lab_ubi9" /tmp/.lab-cpu-warning
fi
# lab_pull IMAGE...   pull images that are not already present (quietly)
lab_pull() { for _i in "$@"; do podman image exists "$_i" || podman pull -q "$_i" >/dev/null; done; }
# lab_ready           signal the Killercoda foreground script that setup finished
lab_ready() { touch /tmp/.lab-ready; echo "Lab ready."; }
rm -f /tmp/.lab-ready
# <<< bootstrap
L=/root/labs/19
STATE=/var/lib/podman-ubi-labs/19          # backups of global config, used by reset.sh
mkdir -p $L/agent $L/signing $L/proxy/allowlist $STATE
lab_pull registry.access.redhat.com/ubi10/ubi-minimal docker.io/library/registry:2

# --- remember the global config we are about to touch, so reset.sh can restore it exactly
P=/etc/containers/policy.json
if [ -f $P ]; then cp -a $P $STATE/policy.json.orig
else
  # Fedora/FCOS ship it in /usr/share only; give the learner an /etc copy to edit
  rm -f $STATE/policy.json.orig; touch $STATE/policy.json.seeded
  mkdir -p /etc/containers && cp /usr/share/containers/policy.json $P
fi
[ -d /etc/containers/systemd ] || touch $STATE/systemd-dir.created
if [ ! -d /etc/containers/registries.d ]; then
  touch $STATE/registries.d.created; mkdir -p /etc/containers/registries.d
  # /etc/containers/registries.d replaces /usr/share/containers/registries.d: keep the vendor files
  for f in /usr/share/containers/registries.d/*.yaml; do
    [ -f "$f" ] && cp "$f" /etc/containers/registries.d/ && echo "${f##*/}" >> $STATE/registries.d.seeded
  done
fi
[ -d /etc/containers/registries.conf.d ] || { touch $STATE/registries.conf.d.created; mkdir -p /etc/containers/registries.conf.d; }

# --- "harbor-standin": a plain registry:2 on port 9900 (scenario 10 covers TLS and auth)
podman rm -f -t 0 capstone-harbor-standin >/dev/null 2>&1
podman run -d --name capstone-harbor-standin -p 9900:5000 docker.io/library/registry:2 >/dev/null
cat > /etc/containers/registries.conf.d/99-capstone-harbor-standin.conf <<'CONF'
# Lab 19: the Harbor stand-in speaks plain HTTP. Real Harbor has TLS: never do this there.
[[registry]]
location = "localhost:9900"
insecure = true
CONF
for _ in $(seq 30); do curl -sf http://localhost:9900/v2/ >/dev/null && break; sleep 1; done

# --- an UNSIGNED image already sits in the registry (think: a compromised CI job pushed it)
skopeo copy -q --remove-signatures \
  containers-storage:registry.access.redhat.com/ubi10/ubi-minimal:latest \
  docker://localhost:9900/sandbox/agent-sandbox:latest

# --- the egress proxy from scenario 18, pre-built
cat > $L/proxy/allowlist/domains.txt <<'CONF'
# Model APIs
api.anthropic.com
api.openai.com
# Package registry
registry.npmjs.org
# Lab test target
.redhat.com
CONF
cat > $L/proxy/squid.conf <<'CONF'
http_port 3128
acl allowed_domains dstdomain "/etc/squid/allowlist/domains.txt"
acl Safe_ports port 80 443
acl CONNECT method CONNECT
http_access deny !Safe_ports
http_access deny CONNECT !Safe_ports
http_access allow allowed_domains
http_access deny all
cache deny all
forwarded_for delete
pid_filename /tmp/squid.pid
shutdown_lifetime 1 seconds
coredump_dir /tmp
access_log stdio:/dev/stdout
cache_log stdio:/dev/stderr
CONF
cat > $L/proxy/Containerfile <<'CONF'
FROM registry.access.redhat.com/ubi10/ubi-minimal
RUN microdnf install -y --nodocs squid && microdnf clean all
COPY squid.conf /etc/squid/squid.conf
COPY allowlist/ /etc/squid/allowlist/
USER squid
EXPOSE 3128
ENTRYPOINT ["/usr/sbin/squid", "-N", "-f", "/etc/squid/squid.conf"]
CONF
podman build -q -t localhost/capstone/egress-proxy:1.0 $L/proxy >/dev/null
lab_ready
