#!/bin/bash
L=/root/labs/10
[ "$(podman inspect -f '{{.State.Running}}' s10-registry 2>/dev/null)" = true ] \
  || { echo "Container s10-registry is not running"; exit 1; }
cmp -s "$L/certs/ca.crt" /etc/containers/certs.d/localhost:9000/ca.crt \
  || { echo "/etc/containers/certs.d/localhost:9000/ca.crt is missing or is not your ca.crt"; exit 1; }
code=$(curl -s -o /dev/null -w '%{http_code}' --cacert "$L/certs/ca.crt" https://localhost:9000/v2/)
[ "$code" = 401 ] || { echo "https://localhost:9000/v2/ should answer 401 without credentials (TLS + auth), got $code"; exit 1; }
code=$(curl -s -o /dev/null -w '%{http_code}' --cacert "$L/certs/ca.crt" \
  -u "robot-ci:$(cat "$L/robot-ci.password")" https://localhost:9000/v2/)
[ "$code" = 200 ] || { echo "robot-ci with the password in robot-ci.password should get 200, got $code"; exit 1; }
logged=$(podman login --get-login localhost:9000 2>/dev/null)
if [ "$logged" != robot-ci ]; then
  for f in /run/containers/0/auth.json /run/user/0/containers/auth.json /root/.config/containers/auth.json; do
    jq -e '.auths["localhost:9000"]' "$f" >/dev/null 2>&1 && logged=robot-ci
  done
fi
[ "$logged" = robot-ci ] || { echo "Not logged in to localhost:9000 as robot-ci (podman login --password-stdin)"; exit 1; }
echo "Registry speaks TLS with your CA, requires auth, and you are logged in as robot-ci"
