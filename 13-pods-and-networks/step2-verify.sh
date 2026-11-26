#!/bin/bash
net=$(podman network inspect s13-sandbox 2>/dev/null | jq '.[0]') || { echo "Network s13-sandbox does not exist"; exit 1; }
[ "$(jq -r .internal <<<"$net")" = true ] || { echo "s13-sandbox is not an --internal network"; exit 1; }
[ "$(podman inspect -f '{{.State.Running}}' s13-agent 2>/dev/null)" = true ] \
  || { echo "Container s13-agent is not running"; exit 1; }
nets=$(podman inspect s13-agent | jq -r '.[0].NetworkSettings.Networks | keys | join(",")')
[ "$nets" = s13-sandbox ] || { echo "s13-agent must be on s13-sandbox only (it is on: $nets)"; exit 1; }
podman inspect s13-backend 2>/dev/null | jq -e '.[0].NetworkSettings.Networks | has("s13-appnet") and has("s13-sandbox")' >/dev/null \
  || { echo "s13-backend should be on both s13-appnet and s13-sandbox (podman network connect)"; exit 1; }
podman exec s13-agent curl -s -m 10 http://s13-backend:8080/ 2>/dev/null | grep -q 'backend-13 OK' \
  || { echo "s13-agent cannot reach http://s13-backend:8080/ over s13-sandbox"; exit 1; }
if podman exec s13-agent curl -s -o /dev/null -m 5 http://1.1.1.1/ 2>/dev/null; then
  echo "s13-agent can reach the internet (1.1.1.1): the sandbox is not isolated"; exit 1
fi
if podman exec s13-agent curl -s -o /dev/null -m 5 https://registry.access.redhat.com/ 2>/dev/null; then
  echo "s13-agent can reach registry.access.redhat.com: the sandbox is not isolated"; exit 1
fi
echo "s13-agent reaches s13-backend by name and nothing outside the sandbox"
