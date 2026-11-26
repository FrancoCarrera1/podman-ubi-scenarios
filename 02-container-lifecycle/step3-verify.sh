#!/bin/bash
pol=$(podman inspect --format '{{.State.Status}} {{.HostConfig.RestartPolicy.Name}}' ticker 2>/dev/null) \
  || { echo "No container named ticker; run it again with --restart=always"; exit 1; }
[ "${pol#* }" = always ] || { echo "ticker's restart policy is '${pol#* }', recreate it with --restart=always"; exit 1; }
[ "${pol%% *}" = running ] || { echo "ticker has the right policy but is ${pol%% *}; podman start ticker"; exit 1; }
f=/root/labs/02/flaky-restarts.txt
[ "$(tr -d '[:space:]' < "$f" 2>/dev/null)" = 3 ] \
  || { echo "$f should contain 3 (flaky's RestartCount after it gave up)"; exit 1; }
if podman container exists flaky; then echo "flaky still exists; remove it with podman rm flaky"; exit 1; fi
echo "ticker restarts always, flaky gave up after 3 retries and is gone"
