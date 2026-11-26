#!/bin/bash
f=/root/labs/19/evidence.txt
[ -s $f ] || { echo "$f does not exist yet"; exit 1; }
D=$(tr -d '[:space:]' < /root/labs/19/agent-sandbox.digest)
ref=$(podman inspect capstone-agent --format '{{.ImageName}}' 2>/dev/null) || { echo "capstone-agent is not running"; exit 1; }
run=${ref##*@}
reg=$(skopeo inspect --no-tags --format '{{.Digest}}' docker://localhost:9900/sandbox/agent-sandbox:1.0.0 2>/dev/null)
[ "$run" = "$D" ] && [ "$reg" = "$D" ] || { echo "Digests differ: signed=$D registry=$reg running=$run"; exit 1; }
grep -qF "$run" $f || { echo "$f should record the digest capstone-agent is running ($run)"; exit 1; }
grep -q 403 $f || { echo "$f should show the proxy refusing example.com with 403"; exit 1; }
out=$(podman exec capstone-agent sh -c '
  echo "$(id -un)"
  awk "/^CapBnd:/ {print \$2}" /proc/self/status
  touch /usr/bin/.probe 2>/dev/null && echo writable || echo ro
  curl -s --max-time 20 -o /dev/null -w "%{http_code}\n" https://api.anthropic.com/v1/models
  curl -s --max-time 20 -o /dev/null -w "%{http_connect}\n" -d x=1 https://example.com/
  curl -s --max-time 5 --noproxy "*" -o /dev/null https://api.anthropic.com/ && echo open || echo closed
' 2>/dev/null)
mapfile -t r <<<"$out"
[ "${r[0]}" = agent ] || { echo "capstone-agent runs as '${r[0]}', not agent"; exit 1; }
[ "${r[1]}" = 0000000000000000 ] || { echo "capstone-agent still has capabilities (CapBnd=${r[1]})"; exit 1; }
[ "${r[2]}" = ro ] || { echo "capstone-agent's root filesystem is writable"; exit 1; }
[ "${r[3]:-000}" != 000 ] || { echo "api.anthropic.com is not reachable through capstone-proxy (allow-list? journalctl -u capstone-proxy)"; exit 1; }
[ "${r[4]}" = 403 ] || { echo "example.com was not refused by the proxy (CONNECT ${r[4]})"; exit 1; }
[ "${r[5]}" = closed ] || { echo "capstone-agent can reach the internet without the proxy"; exit 1; }
echo "Evidence holds: signed digest running, model API reachable, exfiltration refused, no bypass"
