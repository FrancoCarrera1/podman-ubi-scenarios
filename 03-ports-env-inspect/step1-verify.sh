#!/bin/bash
st=$(podman inspect --format '{{.State.Status}} {{.ImageName}}' web03 2>/dev/null) \
  || { echo "No container named web03 yet"; exit 1; }
case $st in
  "running registry.access.redhat.com/ubi10/httpd-24"*) ;;
  running*) echo "web03 must run registry.access.redhat.com/ubi10/httpd-24, it runs: ${st#running }"; exit 1 ;;
  *) echo "web03 is not running (${st%% *}); see podman logs web03"; exit 1 ;;
esac
podman port web03 8080/tcp 2>/dev/null | grep -q ':8300$' \
  || { echo "container port 8080 of web03 is not published on host port 8300 (-p 8300:8080)"; exit 1; }
body=$(curl -s --max-time 5 http://localhost:8300/) \
  || { echo "curl http://localhost:8300/ failed; is httpd up? (podman logs web03)"; exit 1; }
grep -q "Hello from web03" <<<"$body" \
  || { echo "localhost:8300 answers, but not with the lab's index.html (podman cp it to /var/www/html/)"; exit 1; }
echo "web03 serves your page on host port 8300"
