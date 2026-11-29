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
L=/root/labs/09
mkdir -p "$L"
# --- cross-arch emulation: QEMU user-mode + binfmt_misc for the non-native architecture
case "$(uname -m)" in
  x86_64)  foreign=aarch64 ;;
  aarch64) foreign=x86_64 ;;
  *)       foreign=x86_64 ;;
esac
binfmt=/proc/sys/fs/binfmt_misc
mountpoint -q "$binfmt" || mount -t binfmt_misc binfmt_misc "$binfmt" 2>/dev/null
if [ ! -e "$binfmt/qemu-$foreign" ]; then
  echo "Installing QEMU user emulation for $foreign..."
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq && apt-get install -y -qq qemu-user-static >/dev/null
  elif command -v rpm-ostree >/dev/null 2>&1; then
    rpm-ostree install --apply-live --idempotent -y qemu-user-static >/dev/null
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q qemu-user-static
  fi
  systemctl restart systemd-binfmt 2>/dev/null
  # No systemd? Register the handler shipped in binfmt.d directly with the kernel
  for c in /usr/lib/binfmt.d/qemu-$foreign*.conf; do
    [ -e "$binfmt/qemu-$foreign" ] || { [ -f "$c" ] && cat "$c" > "$binfmt/register" 2>/dev/null; }
  done
fi
[ -e "$binfmt/qemu-$foreign" ] || echo "WARNING: no binfmt handler for $foreign; cross-arch RUN steps will fail" >&2
# --- the app: a shell script on ubi-micro, base pinned to the current manifest-list digest
base_digest=$(skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-micro:latest)
cat > "$L/hello.sh" <<'SH'
#!/bin/sh
echo "hello09 running on $(uname -m) | $(cat /etc/build-info)"
SH
cat > "$L/Containerfile" <<CF
# Pinned to the ubi-micro manifest list: every platform resolves from the same release
FROM registry.access.redhat.com/ubi10/ubi-micro@${base_digest}
ARG TARGETPLATFORM
ARG BUILDPLATFORM
COPY --chmod=0755 hello.sh /usr/local/bin/hello
# For the foreign platform this RUN executes under QEMU: keep it tiny
RUN echo "built for \$TARGETPLATFORM on \$BUILDPLATFORM, RUN saw \$(uname -m)" > /etc/build-info
LABEL org.opencontainers.image.title=hello09 \\
      org.opencontainers.image.version=1.0
USER 1001
ENTRYPOINT ["/usr/local/bin/hello"]
CF
lab_pull docker.io/library/registry:2
lab_ready
