#!/bin/bash
set -euo pipefail
podman run -d --name web03 -p 8300:8080 registry.access.redhat.com/ubi10/httpd-24
podman cp /root/labs/03/index.html web03:/var/www/html/index.html
for i in $(seq 30); do curl -sf http://localhost:8300/ && break; sleep 1; done
podman ps --filter name=web03 --format '{{.Names}}  {{.Ports}}'
