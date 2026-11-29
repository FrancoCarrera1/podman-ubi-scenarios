#!/bin/bash
img=localhost/egress-proxy:1.0
podman image exists $img || { echo "Image $img not built yet"; exit 1; }
base=$(podman image inspect $img --format '{{index .Labels "name"}}')
case "$base" in ubi10/ubi-minimal|ubi9/ubi-minimal) ;; *) false;; esac || { echo "$img should be built FROM registry.access.redhat.com/ubi10/ubi-minimal (label name=$base)"; exit 1; }
user=$(podman image inspect $img --format '{{.Config.User}}')
case "$user" in ""|root|0|0:*|root:*) echo "$img runs as root: add USER squid to the Containerfile"; exit 1;; esac
podman run --rm --entrypoint /usr/sbin/squid $img -v >/dev/null 2>&1 || { echo "squid is not installed in $img"; exit 1; }
out=$(podman run --rm --entrypoint /usr/sbin/squid $img -k parse -f /etc/squid/squid.conf 2>&1) \
  || { echo "squid.conf does not parse: $(grep -m1 -iE 'fatal|error' <<<"$out")"; exit 1; }
podman run --rm --entrypoint /bin/sh $img -c 'grep -qE "^[[:space:]]*acl[[:space:]].*dstdomain[[:space:]]+\"/" /etc/squid/squid.conf' \
  || { echo "squid.conf needs an acl that reads the allow-list from a file: acl NAME dstdomain \"/path\""; exit 1; }
echo "$img is built from ubi-minimal, runs as '$user', and its config parses"
