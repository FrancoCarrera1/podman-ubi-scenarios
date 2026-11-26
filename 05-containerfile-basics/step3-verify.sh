#!/bin/bash
d=/root/labs/05
g=$(jq -r .greeting "$d/override.json" 2>/dev/null)
[ "$g" = "Hello, Harbor!" ] || { echo "$d/override.json should hold the greeting for 'Harbor' (pass it after the image name), got '${g}'"; exit 1; }
grep -q '^uid=1001' "$d/id.txt" 2>/dev/null \
  || { echo "$d/id.txt should hold the output of id run as the entrypoint (uid=1001...)"; exit 1; }
left=$(podman ps -aq --filter ancestor=localhost/greeter:1.0)
[ -z "$left" ] || { echo "Leftover greeter containers: $left (use --rm, or podman rm them)"; exit 1; }
echo "You overrode CMD and ENTRYPOINT, and left nothing behind"
