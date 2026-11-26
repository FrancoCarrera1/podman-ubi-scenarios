#!/bin/bash
set -euo pipefail
cd /root/labs/16
podman pod create --name lab16-web -p 9680:8080
podman run -d --pod lab16-web --name lab16-httpd registry.access.redhat.com/ubi10/httpd-24:latest
podman ps --pod --filter pod=lab16-web
podman kube generate lab16-web -f lab16-web.yaml
cat lab16-web.yaml
podman pod rm -f lab16-web
podman kube play lab16-web.yaml
podman ps --pod --filter pod=lab16-web
for _ in $(seq 1 20); do curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9680/ | grep -Eq '200|403' && break; sleep 1; done
