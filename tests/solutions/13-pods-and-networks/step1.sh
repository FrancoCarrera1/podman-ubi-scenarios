#!/bin/bash
set -euo pipefail
podman network create s13-appnet
podman run -d --name s13-backend --network s13-appnet \
  -v /root/labs/13/www:/var/www/html:ro,Z registry.access.redhat.com/ubi10/httpd-24
podman run --rm --network s13-appnet registry.access.redhat.com/ubi10/ubi-minimal \
  curl -s --retry 10 --retry-connrefused --retry-delay 1 http://s13-backend:8080/ > /root/labs/13/dns.txt
cat /root/labs/13/dns.txt
podman run --rm registry.access.redhat.com/ubi10/ubi-minimal \
  curl -sS -m 5 http://s13-backend:8080/ || echo "no DNS on the default network"
