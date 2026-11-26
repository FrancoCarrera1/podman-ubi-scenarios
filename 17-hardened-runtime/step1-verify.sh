#!/bin/bash
c=hardened-agent
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container $c is not running (podman run -d --name $c ... sleep infinity)"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] \
  || { echo "$c does not have a read-only root filesystem (--read-only)"; exit 1; }
podman inspect $c | jq -e '.[0].Mounts[] | select(.Type=="volume" and .Name=="hardened-workspace" and .Destination=="/workspace")' >/dev/null \
  || { echo "Volume hardened-workspace is not mounted on /workspace in $c"; exit 1; }
if podman exec $c sh -c 'touch /usr/bin/.probe' >/dev/null 2>&1; then
  podman exec $c rm -f /usr/bin/.probe; echo "Writing to /usr/bin worked: the root filesystem is not read-only"; exit 1
fi
podman exec $c sh -c 'touch /tmp/.probe' >/dev/null 2>&1 \
  || { echo "/tmp is not writable inside $c (add --tmpfs /tmp)"; exit 1; }
podman exec $c sh -c 'touch /workspace/.probe && rm -f /workspace/.probe' >/dev/null 2>&1 \
  || { echo "/workspace is not writable inside $c"; exit 1; }
echo "Read-only root, writable /tmp and /workspace"
