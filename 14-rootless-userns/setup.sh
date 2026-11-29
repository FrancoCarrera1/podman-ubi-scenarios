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
# --- rootless prerequisites (Ubuntu: newuidmap, slirp4netns, user D-Bus, machinectl) ---
if command -v apt-get >/dev/null 2>&1; then
  pk=()
  command -v newuidmap >/dev/null 2>&1 || pk+=(uidmap)
  command -v slirp4netns >/dev/null 2>&1 || pk+=(slirp4netns)
  command -v machinectl >/dev/null 2>&1 || pk+=(systemd-container)
  [ -e /usr/lib/systemd/user/dbus.socket ] || pk+=(dbus-user-session)
  if [ ${#pk[@]} -gt 0 ]; then
    echo "Installing ${pk[*]}..."
    apt-get update -qq && apt-get install -y -qq "${pk[@]}" >/dev/null
  fi
fi

# --- the unprivileged user (created only if missing; reset.sh deletes it only if we made it) ---
STATE=/var/lib/podman-ubi-labs; mkdir -p "$STATE"
if ! id student >/dev/null 2>&1; then
  useradd -m -s /bin/bash student && touch "$STATE/student-created-by-14"
fi
grep -q '^student:' /etc/subuid 2>/dev/null || usermod --add-subuids 2000000-2065535 student
grep -q '^student:' /etc/subgid 2>/dev/null || usermod --add-subgids 2000000-2065535 student
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)

# Linger starts student's systemd user manager now and at every boot (/run/user/UID, D-Bus).
loginctl enable-linger student
for _ in $(seq 1 30); do [ -S "/run/user/$SU/bus" ] && break; sleep 1; done

# Login shells (su -, runuser -l) do not always get a systemd session; fill in the env.
cat > /etc/profile.d/lab14-student-env.sh <<'ENV'
if [ "$(id -un)" = student ]; then
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
  export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
fi
ENV

as_student() {
  ( cd "$SH" && runuser -u student -- env HOME="$SH" USER=student LOGNAME=student \
      XDG_RUNTIME_DIR="/run/user/$SU" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
}

# Ubuntu 24.04 can restrict unprivileged user namespaces via AppArmor; make sure rootless works.
if ! as_student podman unshare true >/dev/null 2>&1; then
  if [ "$(sysctl -n kernel.apparmor_restrict_unprivileged_userns 2>/dev/null)" = 1 ]; then
    sysctl -qw kernel.apparmor_restrict_unprivileged_userns=0
  fi
  as_student podman system migrate >/dev/null 2>&1
fi

# --- fixtures in student's home (the repo itself may not be readable by student) ---
install -d -o student -g student -m 755 "$SH/labs" "$SH/labs/14" "$SH/labs/14/shared"
echo "written by student on the host" > "$SH/labs/14/shared/hello.txt"
chown student:student "$SH/labs/14/shared/hello.txt"
mkdir -p /root/labs/14
ln -sfn "$SH/labs/14" /root/labs/14/student-lab

# Rootless podman has its own image store in ~/.local/share/containers: pre-pull there.
as_student podman image exists registry.access.redhat.com/ubi10/ubi-minimal:latest \
  || as_student podman pull -q registry.access.redhat.com/ubi10/ubi-minimal:latest >/dev/null
lab_ready
