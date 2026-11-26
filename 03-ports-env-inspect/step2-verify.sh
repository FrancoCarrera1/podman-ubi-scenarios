#!/bin/bash
[ "$(podman inspect --format '{{.State.Running}}' cfg03 2>/dev/null)" = true ] \
  || { echo "No running container named cfg03 (ubi-minimal, sleep infinity)"; exit 1; }
for kv in APP_MODE=sandbox APP_OWNER=platform-team APP_LOG_LEVEL=info; do
  k=${kv%%=*}; v=$(podman exec cfg03 printenv "$k" 2>/dev/null)
  [ "$k=$v" = "$kv" ] || { echo "Inside cfg03, $k is '${v}' but should be '${kv#*=}'"; exit 1; }
done
echo "cfg03 has APP_MODE from the file, APP_OWNER from -e, and -e overrode APP_LOG_LEVEL"
