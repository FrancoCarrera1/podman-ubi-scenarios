#!/bin/bash
d=/root/labs/04
[ "$(podman inspect --format '{{.State.Running}}' bind04 2>/dev/null)" = true ] \
  || { echo "No running container named bind04"; exit 1; }
mounts=$(podman inspect --format '{{range .Mounts}}{{.Destination}}={{.Source}}:{{.RW}} {{end}}' bind04)
grep -qw "/config=$d/config:false" <<<"$mounts" \
  || { echo "bind04 must mount $d/config at /config read-only (:ro,Z); it has: $mounts"; exit 1; }
grep -qw "/out=$d/out:true" <<<"$mounts" \
  || { echo "bind04 must mount $d/out at /out read-write (:Z); it has: $mounts"; exit 1; }
cmp -s "$d/out/seen.txt" "$d/config/agent.conf" \
  || { echo "$d/out/seen.txt should be a copy of agent.conf, written from inside bind04"; exit 1; }
grep -qi "read-only file system" "$d/ro-proof.txt" 2>/dev/null \
  || { echo "$d/ro-proof.txt should contain the 'Read-only file system' error from writing to /config"; exit 1; }
extra=$(ls -A "$d/config" | grep -vx agent.conf)
[ -z "$extra" ] || { echo "$d/config should only contain agent.conf, found: $extra (is it really read-only?)"; exit 1; }
echo "read-only /config, writable /out, and proof that writes to /config fail"
