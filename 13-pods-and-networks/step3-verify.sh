#!/bin/bash
[ "$(podman pod inspect s13-web 2>/dev/null | jq -r 'if type == "array" then .[0] else . end | .State')" = Running ] \
  || { echo "Pod s13-web does not exist or is not running"; exit 1; }
for c in s13-web-httpd s13-web-sidecar; do
  [ "$(podman inspect -f '{{.State.Running}}' "$c" 2>/dev/null)" = true ] || { echo "Container $c is not running"; exit 1; }
  podman ps --filter pod=s13-web --format '{{.Names}}' | grep -qx "$c" || { echo "Container $c is not in pod s13-web"; exit 1; }
done
curl -s -m 5 http://localhost:9300/ | grep -q 'backend-13 OK' \
  || { echo "http://localhost:9300/ does not serve the page (publish 9300:8080 on the pod)"; exit 1; }
podman logs s13-web-sidecar 2>/dev/null | grep -q 'backend-13 OK' \
  || { echo "s13-web-sidecar's logs don't show the page from http://localhost:8080/ yet"; exit 1; }
echo "Pod s13-web: sidecar reaches httpd on localhost, host reaches it on 9300"
