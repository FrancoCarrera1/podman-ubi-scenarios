#!/bin/bash
D=$(tr -d '[:space:]' < /root/labs/19/agent-sandbox.digest 2>/dev/null)
[ -n "$D" ] || { echo "/root/labs/19/agent-sandbox.digest is missing (step 2)"; exit 1; }
for u in capstone-proxy capstone-agent; do
  [ -f /etc/containers/systemd/$u.container ] || { echo "/etc/containers/systemd/$u.container does not exist"; exit 1; }
  systemctl is-active --quiet $u.service || { echo "$u.service is not active (journalctl -u $u.service)"; exit 1; }
done
a=$(podman inspect capstone-agent 2>/dev/null) || { echo "No container named capstone-agent (ContainerName=capstone-agent)"; exit 1; }
p=$(podman inspect capstone-proxy 2>/dev/null) || { echo "No container named capstone-proxy (ContainerName=capstone-proxy)"; exit 1; }
jq -e --arg d "$D" '.[0].ImageName | endswith("@" + $d)' <<<"$a" >/dev/null \
  || { echo "capstone-agent must reference the image by digest: Image=localhost:9900/sandbox/agent-sandbox@$D"; exit 1; }
podman image inspect "$(jq -r '.[0].Image' <<<"$a")" | jq -e --arg r "localhost:9900/sandbox/agent-sandbox@$D" '.[0].RepoDigests | index($r)' >/dev/null \
  || { echo "capstone-agent's image is not the one pulled as localhost:9900/sandbox/agent-sandbox@$D"; exit 1; }
[ "$(jq -r '.[0].HostConfig.ReadonlyRootfs' <<<"$a")" = true ] || { echo "capstone-agent: ReadOnly=true"; exit 1; }
[ "$(jq -r '.[0].Config.User' <<<"$a")" = agent ] || { echo "capstone-agent: User=agent"; exit 1; }
jq -e '(.[0].EffectiveCaps // []) | length == 0' <<<"$a" >/dev/null || { echo "capstone-agent: DropCapability=ALL"; exit 1; }
jq -e '.[0].HostConfig.SecurityOpt // [] | any(test("no-new-privileges"))' <<<"$a" >/dev/null || { echo "capstone-agent: NoNewPrivileges=true"; exit 1; }
jq -e '(.[0].HostConfig.PidsLimit // 0) > 0' <<<"$a" >/dev/null || { echo "capstone-agent: set a PidsLimit"; exit 1; }
jq -e '.[0].Mounts[] | select(.Type == "volume" and .Destination == "/workspace")' <<<"$a" >/dev/null || { echo "capstone-agent: mount the workspace volume on /workspace"; exit 1; }
jq -e '.[0].Config.Env[] | select(test("^(HTTPS_PROXY|https_proxy)=http://capstone-proxy:3128"))' <<<"$a" >/dev/null || { echo "capstone-agent: Environment=HTTPS_PROXY=http://capstone-proxy:3128"; exit 1; }
anets=$(jq -r '.[0].NetworkSettings.Networks | keys[]' <<<"$a")
[ "$(wc -l <<<"$anets")" = 1 ] || { echo "capstone-agent must be on exactly one network (the internal one)"; exit 1; }
[ "$(podman network inspect "$anets" --format '{{.Internal}}')" = true ] || { echo "capstone-agent's network $anets is not internal (Internal=true)"; exit 1; }
pnets=$(jq -r '.[0].NetworkSettings.Networks | keys[]' <<<"$p")
grep -qx "$anets" <<<"$pnets" || { echo "capstone-proxy is not on $anets"; exit 1; }
outside=0; for n in $pnets; do [ "$(podman network inspect "$n" --format '{{.Internal}}')" = false ] && outside=1; done
[ $outside = 1 ] || { echo "capstone-proxy needs a second, non-internal network to reach the internet"; exit 1; }
[ "$(jq -r '.[0].HostConfig.ReadonlyRootfs' <<<"$p")" = true ] || { echo "capstone-proxy: ReadOnly=true"; exit 1; }
echo "Quadlet services active; capstone-agent runs $D, hardened, internal network only"
