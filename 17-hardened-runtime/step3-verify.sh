#!/bin/bash
c=hardened-agent
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] \
  || { echo "Container $c is not running"; exit 1; }
cg=$(podman exec $c sh -c 'cd /sys/fs/cgroup && echo "$(cat pids.max) $(cat memory.max) $(cut -d" " -f1 cpu.max)"') \
  || { echo "could not read cgroup files inside $c"; exit 1; }
read -r pids mem cpu <<<"$cg"
[ "$pids" = 128 ] || { echo "pids.max is $pids, expected 128 (--pids-limit 128)"; exit 1; }
[ "$mem" = $((512*1024*1024)) ] || { echo "memory.max is $mem, expected 536870912 (--memory 512m)"; exit 1; }
[ "$cpu" = 100000 ] || { echo "cpu.max quota is $cpu, expected 100000 = one CPU (--cpus 1)"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] \
  || { echo "Keep --read-only from step 1"; exit 1; }
[ "$(podman exec $c id -u)" != 0 ] || { echo "Keep the non-root user from step 2"; exit 1; }
podman exec $c awk '/^CapBnd:/ {exit ($2 == "0000000000000000") ? 0 : 1}' /proc/self/status \
  || { echo "Keep --cap-drop=ALL from step 2"; exit 1; }
podman exec $c awk '/^NoNewPrivs:/ {exit ($2 == 1) ? 0 : 1}' /proc/self/status \
  || { echo "Keep --security-opt no-new-privileges from step 2"; exit 1; }
echo "Limits in place: 128 pids, 512 MiB, 1 CPU (and still hardened)"
