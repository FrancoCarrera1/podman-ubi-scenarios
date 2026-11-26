#!/bin/bash
c=offline-agent
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container $c is not running"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.NetworkMode}}')" = none ] \
  || { echo "$c is attached to a network (use --network none)"; exit 1; }
ifs=$(podman exec $c ls /sys/class/net | tr '\n' ' ')
[ "$ifs" = "lo " ] || { echo "$c has network interfaces besides lo: $ifs"; exit 1; }
if podman exec $c curl -s --max-time 5 -o /dev/null https://registry.access.redhat.com/v2/ 2>/dev/null; then
  echo "$c can still reach the internet"; exit 1
fi
podman exec $c test -r /workspace/notes.txt || { echo "Mount the hardened-workspace volume on /workspace in $c"; exit 1; }
if podman exec $c sh -c 'touch /workspace/.probe' 2>/dev/null; then
  podman exec $c rm -f /workspace/.probe; echo "/workspace is writable in $c: mount it read-only (:ro)"; exit 1
fi
status=$(podman exec $c cat /proc/self/status)
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] || { echo "$c needs --read-only"; exit 1; }
[ "$(awk '/^Uid:/ {print $2}' <<<"$status")" != 0 ] || { echo "$c runs as root (--user 1000:1000)"; exit 1; }
awk '/^CapBnd:/ {exit ($2 == "0000000000000000") ? 0 : 1}' <<<"$status" || { echo "$c still has capabilities (--cap-drop=ALL)"; exit 1; }
awk '/^NoNewPrivs:/ {exit ($2 == 1) ? 0 : 1}' <<<"$status" || { echo "$c needs --security-opt no-new-privileges"; exit 1; }
[ "$(podman exec $c cat /sys/fs/cgroup/pids.max)" != max ] || { echo "$c has no --pids-limit"; exit 1; }
[ "$(podman exec $c cat /sys/fs/cgroup/memory.max)" != max ] || { echo "$c has no --memory limit"; exit 1; }
echo "offline-agent: no network, read-only workspace, fully hardened"
