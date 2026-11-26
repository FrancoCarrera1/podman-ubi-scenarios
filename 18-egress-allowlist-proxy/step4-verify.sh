#!/bin/bash
f=/root/labs/18/proxy/allowlist/domains.txt
grep -qE '^[[:space:]]*\.?api\.github\.com[[:space:]]*$' "$f" 2>/dev/null || { echo "api.github.com is not in $f"; exit 1; }
grep -qE '^[[:space:]]*api\.anthropic\.com' "$f" || { echo "api.anthropic.com disappeared from $f: append, don't overwrite"; exit 1; }
[ "$(podman inspect egress-proxy --format '{{.State.Running}}' 2>/dev/null)" = true ] || { echo "egress-proxy is not running"; exit 1; }
started=$(podman inspect egress-proxy --format '{{.State.StartedAt.Unix}}')
edited=$(stat -c %Y "$f")
[ "$started" -lt "$edited" ] || { echo "egress-proxy was (re)started after the edit: reload it instead (podman kill --signal HUP egress-proxy)"; exit 1; }
conn=$(podman exec sandboxed-agent curl -s --max-time 20 -o /dev/null -w '%{http_connect}' https://api.github.com/)
[ "$conn" = 200 ] || { echo "api.github.com is still refused (CONNECT '$conn'): did you reload squid?"; exit 1; }
conn=$(podman exec sandboxed-agent curl -s --max-time 20 -o /dev/null -w '%{http_connect}' https://example.com/)
[ "$conn" = 403 ] || { echo "example.com should still be refused (CONNECT '$conn')"; exit 1; }
echo "api.github.com admitted by a live reload; example.com still refused"
