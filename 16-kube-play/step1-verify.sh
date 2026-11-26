#!/bin/bash
f=/root/labs/16/lab16-web.yaml
[ -s "$f" ] || { echo "$f is missing: create it with podman kube generate"; exit 1; }
grep -Eq '^kind:[[:space:]]*Pod' "$f" || { echo "$f has no 'kind: Pod': was it generated from the pod?"; exit 1; }
grep -Eq 'hostPort:[[:space:]]*9680' "$f" || { echo "$f has no hostPort 9680: publish -p 9680:8080 on the pod"; exit 1; }
grep -q 'ubi10/httpd-24' "$f" || { echo "$f does not reference the ubi10/httpd-24 image"; exit 1; }
if podman container exists lab16-httpd; then
  echo "The imperative container lab16-httpd still exists: remove the original pod before playing the YAML"; exit 1
fi
[ "$(podman container inspect lab16-web-lab16-httpd --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container lab16-web-lab16-httpd is not running: podman kube play $f"; exit 1; }
# No index.html yet, so Apache answers 403 (its welcome page). Any answer proves the port works.
code=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' http://localhost:9680/ 2>/dev/null)
case $code in 200|403) ;; *) echo "Apache does not answer on http://localhost:9680/ yet (got '${code:-nothing}')"; exit 1 ;; esac
echo "lab16-web was rebuilt from YAML (its container is now lab16-web-lab16-httpd)"
