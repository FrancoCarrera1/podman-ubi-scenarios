#!/bin/bash
n=$(podman network inspect sandbox-internal --format '{{.Internal}}' 2>/dev/null) || { echo "Network sandbox-internal does not exist"; exit 1; }
[ "$n" = true ] || { echo "sandbox-internal must be created with --internal"; exit 1; }
n=$(podman network inspect sandbox-egress --format '{{.Internal}}' 2>/dev/null) || { echo "Network sandbox-egress does not exist"; exit 1; }
[ "$n" = false ] || { echo "sandbox-egress must be a normal (non-internal) network"; exit 1; }
c=egress-proxy
[ "$(podman inspect $c --format '{{.State.Running}}' 2>/dev/null)" = true ] || { echo "Container $c is not running"; exit 1; }
[ "$(podman inspect $c --format '{{.ImageName}}')" = localhost/egress-proxy:1.0 ] || { echo "$c should run localhost/egress-proxy:1.0"; exit 1; }
nets=$(podman inspect $c | jq -r '.[0].NetworkSettings.Networks | keys | sort | join(",")')
[ "$nets" = "sandbox-egress,sandbox-internal" ] || { echo "$c must be on exactly sandbox-egress and sandbox-internal (now: $nets)"; exit 1; }
podman inspect $c | jq -e '.[0].Mounts[] | select(.Destination=="/etc/squid/allowlist" and .Source=="/root/labs/18/proxy/allowlist" and .RW==false)' >/dev/null \
  || { echo "Bind-mount /root/labs/18/proxy/allowlist read-only on /etc/squid/allowlist"; exit 1; }
[ "$(podman inspect $c --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] || { echo "Harden the proxy too: --read-only"; exit 1; }
podman exec $c awk '/^CapBnd:/ {exit ($2 == "0000000000000000") ? 0 : 1}' /proc/1/status || { echo "Harden the proxy too: --cap-drop=ALL"; exit 1; }
[ "$(podman exec $c id -u)" != 0 ] || { echo "Squid runs as root in $c"; exit 1; }
code=$(podman exec $c curl -s --max-time 20 -o /dev/null -w '%{http_code}' -x http://127.0.0.1:3128 https://registry.access.redhat.com/v2/)
case "$code" in 2??|3??|401) ;; *) echo "registry.access.redhat.com through the proxy returned '$code' (is .redhat.com on the list? is squid up? podman logs $c)"; exit 1;; esac
conn=$(podman exec $c curl -s --max-time 20 -o /dev/null -w '%{http_connect}' -x http://127.0.0.1:3128 https://example.com/)
[ "$conn" = 403 ] || { echo "example.com through the proxy got CONNECT '$conn', expected 403 (end with http_access deny all)"; exit 1; }
echo "Doorman is up on both networks: redhat.com -> $code, example.com -> 403"
