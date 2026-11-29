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
L=/root/labs/07
mkdir -p "$L"
cat > "$L/go.mod" <<'GO'
module example.com/hello07

go 1.22
GO
cat > "$L/main.go" <<'GO'
// hello07: a tiny HTTP service with no dependencies outside the standard library.
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"runtime"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		host, _ := os.Hostname()
		fmt.Fprintf(w, "hello07 from %s: uid=%d arch=%s go=%s\n",
			host, os.Getuid(), runtime.GOARCH, runtime.Version())
	})
	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "ok")
	})
	log.Println("hello07 listening on :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
GO
lab_pull registry.access.redhat.com/ubi10/go-toolset registry.access.redhat.com/ubi10/ubi-micro
lab_ready
