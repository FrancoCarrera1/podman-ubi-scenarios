#!/bin/bash
set -euo pipefail
podman pod create --name s13-web -p 9300:8080
podman run -d --pod s13-web --name s13-web-httpd \
  -v /root/labs/13/www:/var/www/html:ro,Z registry.access.redhat.com/ubi10/httpd-24
podman run -d --pod s13-web --name s13-web-sidecar registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do curl -s http://localhost:8080/; sleep 3; done'
curl -s --retry 10 --retry-connrefused --retry-delay 1 http://localhost:9300/
sleep 4
podman logs --tail 3 s13-web-sidecar
podman ps --pod --filter pod=s13-web
