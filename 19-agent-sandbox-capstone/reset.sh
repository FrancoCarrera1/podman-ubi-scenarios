#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates and restore global config.
STATE=/var/lib/podman-ubi-labs/19
Q=/etc/containers/systemd
systemctl stop capstone-agent.service capstone-proxy.service capstone-internal-network.service \
  capstone-egress-network.service capstone-workspace-volume.service >/dev/null 2>&1
rm -f $Q/capstone-internal.network $Q/capstone-egress.network $Q/capstone-workspace.volume \
      $Q/capstone-proxy.container $Q/capstone-agent.container
[ -f $STATE/systemd-dir.created ] && rmdir $Q 2>/dev/null
systemctl daemon-reload >/dev/null 2>&1
systemctl reset-failed capstone-agent.service capstone-proxy.service capstone-internal-network.service \
  capstone-egress-network.service capstone-workspace-volume.service >/dev/null 2>&1

for c in capstone-agent capstone-proxy capstone-harbor-standin; do podman rm -f -v -i -t 0 "$c" >/dev/null 2>&1; done
for n in systemd-capstone-internal systemd-capstone-egress; do podman network rm -f "$n" >/dev/null 2>&1; done
podman volume rm -f systemd-capstone-workspace >/dev/null 2>&1
for id in $(podman images --format '{{.ID}} {{.Repository}}' | awk '$2 ~ /^localhost:9900\/sandbox\// {print $1}' | sort -u); do
  podman rmi -f "$id" >/dev/null 2>&1
done
podman rmi -f localhost/capstone/egress-proxy:1.0 >/dev/null 2>&1

rm -f /etc/containers/registries.d/capstone-harbor-standin.yaml /etc/containers/registries.conf.d/99-capstone-harbor-standin.conf
if [ -f $STATE/registries.d.seeded ]; then
  while read -r f; do
    cmp -s "/etc/containers/registries.d/$f" "/usr/share/containers/registries.d/$f" && rm -f "/etc/containers/registries.d/$f"
  done < $STATE/registries.d.seeded
fi
[ -f $STATE/registries.d.created ] && rmdir /etc/containers/registries.d 2>/dev/null
[ -f $STATE/registries.conf.d.created ] && rmdir /etc/containers/registries.conf.d 2>/dev/null

# policy.json: remove only our scope (other labs may edit theirs concurrently), then restore
# the original byte for byte if nothing else changed.
P=/etc/containers/policy.json
norm='del(.transports.docker["localhost:9900"]) | if .transports.docker == {} then del(.transports.docker) else . end | if .transports == {} then del(.transports) else . end'
if [ -f $P ] && jq -e '.transports.docker["localhost:9900"]' $P >/dev/null 2>&1; then
  jq 'del(.transports.docker["localhost:9900"])' $P > $P.lab19 && cat $P.lab19 > $P; rm -f $P.lab19
fi
if [ -f $STATE/policy.json.orig ] && [ -f $P ] && [ "$(jq -S "$norm" $P)" = "$(jq -S "$norm" $STATE/policy.json.orig)" ]; then
  cat $STATE/policy.json.orig > $P
fi
if [ -f $STATE/policy.json.seeded ] && [ -f $P ] && [ "$(jq -S "$norm" $P)" = "$(jq -S "$norm" /usr/share/containers/policy.json)" ]; then
  rm -f $P
fi

rm -rf /root/labs/19 $STATE
rmdir /var/lib/podman-ubi-labs 2>/dev/null
true
