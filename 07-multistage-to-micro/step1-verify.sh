#!/bin/bash
img=localhost/hello07:1.0
podman image exists "$img" || { echo "Image $img not found: build it from /root/labs/07"; exit 1; }
user=$(podman image inspect --format '{{.Config.User}}' "$img")
[ "${user%%:*}" = 1001 ] || { echo "$img runs as user '${user:-root}', expected USER 1001"; exit 1; }
podman run --rm --entrypoint /bin/sh "$img" -c 'test -x /usr/local/bin/hello07' 2>/dev/null \
  || { echo "/usr/local/bin/hello07 is missing or not executable in $img"; exit 1; }
podman run --rm --entrypoint /bin/sh "$img" -c 'command -v go || test -e /usr/bin/microdnf || test -d /opt/app-root/src' >/dev/null 2>&1 \
  && { echo "$img still contains the toolchain or a package manager: the final stage must be FROM ubi10/ubi-micro"; exit 1; }
ep=$(podman image inspect --format '{{json .Config.Entrypoint}}{{json .Config.Cmd}}' "$img")
grep -q 'hello07' <<<"$ep" || { echo "$img does not start hello07 by default (set ENTRYPOINT)"; exit 1; }
echo "$img is a micro image with only the hello07 binary, running as uid 1001"
