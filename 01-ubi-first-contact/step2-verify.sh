#!/bin/bash
f=/root/labs/01/ubi-init.digest
[ -s "$f" ] || { echo "$f is missing or empty"; exit 1; }
got=$(tr -d '[:space:]' < "$f")
want=$(skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-init:latest) \
  || { echo "could not reach the registry to compare, try again"; exit 1; }
[ "$got" = "$want" ] || { echo "Digest in $f ($got) does not match the registry ($want)"; exit 1; }
if podman image exists registry.access.redhat.com/ubi10/ubi-init:latest; then
  echo "ubi-init was pulled. The point was to inspect it remotely; remove it with podman rmi"; exit 1
fi
echo "Correct digest, and ubi-init was never pulled"
