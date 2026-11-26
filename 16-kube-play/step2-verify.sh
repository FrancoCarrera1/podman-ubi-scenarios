#!/bin/bash
c=lab16-web-httpd
[ "$(podman container inspect "$c" --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container $c is not running: play /root/labs/16/web.yaml (pod lab16-web, container httpd)"; exit 1; }
g=$(podman exec "$c" printenv GREETING 2>/dev/null)
[ "$g" = "Hello from a ConfigMap" ] || { echo "GREETING in $c is '$g', expected it from ConfigMap lab16-config"; exit 1; }
curl -fsS --max-time 5 http://localhost:9680/ 2>/dev/null | grep -q "page from a ConfigMap" \
  || { echo "http://localhost:9680/ does not serve index.html from the ConfigMap"; exit 1; }
podman volume exists lab16-data || { echo "Named volume lab16-data does not exist (PersistentVolumeClaim)"; exit 1; }
podman exec "$c" test -s /data/survived.txt 2>/dev/null \
  || { echo "/data/survived.txt is missing in $c: write it, kube down, play again"; exit 1; }
echo "ConfigMap env + page served, and /data persisted in volume lab16-data"
