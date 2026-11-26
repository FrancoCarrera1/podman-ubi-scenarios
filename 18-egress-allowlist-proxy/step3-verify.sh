#!/bin/bash
c=sandboxed-agent
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] || { echo "Container $c is not running"; exit 1; }
nets=$(podman inspect $c | jq -r '.[0].NetworkSettings.Networks | keys | join(",")')
[ "$nets" = sandbox-internal ] || { echo "$c must be on sandbox-internal only (now: $nets)"; exit 1; }
podman inspect $c | jq -e '.[0].Config.Env[] | select(test("^(HTTPS_PROXY|https_proxy)=http://egress-proxy:3128/?$"))' >/dev/null \
  || { echo "Set HTTPS_PROXY / https_proxy=http://egress-proxy:3128 in $c"; exit 1; }
[ "$(podman exec $c id -u)" != 0 ] || { echo "$c runs as root (use --user 1000:1000)"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] || { echo "$c needs --read-only"; exit 1; }
podman exec $c awk '/^CapBnd:/ {exit ($2 == "0000000000000000") ? 0 : 1}' /proc/self/status || { echo "$c needs --cap-drop=ALL"; exit 1; }
code=$(podman exec $c curl -s --max-time 20 -o /dev/null -w '%{http_code}' https://registry.access.redhat.com/v2/)
case "$code" in 2??|3??|401) ;; *) echo "The agent cannot reach registry.access.redhat.com through the proxy (got '$code')"; exit 1;; esac
conn=$(podman exec $c curl -s --max-time 20 -o /dev/null -w '%{http_connect}' https://example.com/)
[ "$conn" = 403 ] || { echo "example.com should be refused by the proxy with 403 (got CONNECT '$conn')"; exit 1; }
if podman exec $c curl -s --max-time 5 --noproxy '*' -o /dev/null https://registry.access.redhat.com/v2/; then
  echo "The agent reached the internet WITHOUT the proxy: is it on a non-internal network?"; exit 1
fi
podman logs egress-proxy 2>/dev/null | grep -q 'TCP_DENIED/403 .*CONNECT example.com:443' \
  || { echo "No TCP_DENIED entry for example.com in 'podman logs egress-proxy' (access_log stdio:/dev/stdout?)"; exit 1; }
echo "Agent is boxed in: allowed -> $code, example.com -> 403 (logged), bypass -> no route"
