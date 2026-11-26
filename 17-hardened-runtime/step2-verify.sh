#!/bin/bash
c=hardened-agent
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container $c is not running"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] \
  || { echo "Keep the read-only root filesystem from step 1 (--read-only)"; exit 1; }
status=$(podman exec $c cat /proc/self/status) || { echo "could not exec into $c"; exit 1; }
uid=$(awk '/^Uid:/ {print $2}' <<<"$status")
[ "$uid" != 0 ] || { echo "$c still runs as root (use --user 1000:1000)"; exit 1; }
awk '/^CapBnd:/ {exit ($2 == "0000000000000000") ? 0 : 1}' <<<"$status" \
  || { echo "CapBnd is not zero: capabilities were not all dropped (--cap-drop=ALL)"; exit 1; }
awk '/^CapEff:/ {exit ($2 == "0000000000000000") ? 0 : 1}' <<<"$status" \
  || { echo "CapEff is not zero inside $c"; exit 1; }
awk '/^NoNewPrivs:/ {exit ($2 == 1) ? 0 : 1}' <<<"$status" \
  || { echo "NoNewPrivs is 0 (add --security-opt no-new-privileges)"; exit 1; }
podman exec $c sh -c 'touch /workspace/.probe && rm -f /workspace/.probe' >/dev/null 2>&1 \
  || { echo "UID $uid cannot write /workspace (hint: the :U volume option)"; exit 1; }
podman exec $c test -s /workspace/notes.txt \
  || { echo "/workspace/notes.txt from step 1 is gone: reuse the hardened-workspace volume"; exit 1; }
echo "Non-root (uid $uid), no capabilities, no new privileges, workspace still writable"
