#!/bin/bash
net=$(podman network inspect s13-appnet 2>/dev/null | jq '.[0]') || { echo "Network s13-appnet does not exist"; exit 1; }
[ "$(jq -r .dns_enabled <<<"$net")" = true ] || { echo "s13-appnet has DNS disabled; recreate it without --disable-dns"; exit 1; }
[ "$(podman inspect -f '{{.State.Running}}' s13-backend 2>/dev/null)" = true ] \
  || { echo "Container s13-backend is not running"; exit 1; }
podman inspect s13-backend | jq -e '.[0].NetworkSettings.Networks | has("s13-appnet")' >/dev/null \
  || { echo "s13-backend is not attached to s13-appnet"; exit 1; }
grep -q 'backend-13 OK' /root/labs/13/dns.txt 2>/dev/null \
  || { echo "/root/labs/13/dns.txt should hold the page you fetched from http://s13-backend:8080/"; exit 1; }
podman run --rm --network s13-appnet registry.access.redhat.com/ubi10/ubi-minimal \
  curl -s -m 10 http://s13-backend:8080/ 2>/dev/null | grep -q 'backend-13 OK' \
  || { echo "A container on s13-appnet cannot fetch http://s13-backend:8080/ (is /root/labs/13/www mounted?)"; exit 1; }
echo "s13-backend answers by name on s13-appnet"
