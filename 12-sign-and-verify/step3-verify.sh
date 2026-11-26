#!/bin/bash
P=/etc/containers/policy.json; S=/var/lib/lab12; R=docker://localhost:9200/team/agent-sandbox
jq -e . "$P" >/dev/null 2>&1 || { echo "$P is not valid JSON: every pull is broken until you fix it"; exit 1; }
e=$(jq -c '.transports.docker["localhost:9200"] // empty' "$P")
[ -n "$e" ] || { echo "No transports.docker[\"localhost:9200\"] entry in $P"; exit 1; }
[ "$(jq -r '.[0].type' <<<"$e")" = sigstoreSigned ] || { echo "The localhost:9200 entry should be type sigstoreSigned"; exit 1; }
k=$(jq -r '.[0].keyPath // empty' <<<"$e")
cmp -s "$k" /root/labs/12/keys/lab12.pub || { echo "keyPath ($k) should point at a copy of lab12.pub"; exit 1; }
norm='del(.transports.docker["localhost:9200"])
  | if .transports.docker == {} then del(.transports.docker) else . end
  | if .transports == {} then del(.transports) else . end'
if [ -f "$S/policy.start" ] && [ "$(jq -S "$norm" "$P")" != "$(jq -S "$norm" "$S/policy.start")" ]; then
  echo "Only add the localhost:9200 entry: the default and other entries of $P changed"; exit 1
fi
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
skopeo copy -q --remove-signatures --src-tls-verify=false "$R:1.0" "dir:$t/signed" >/dev/null 2>&1 \
  || { echo "The signed :1.0 image no longer passes the policy (check keyPath / registries.d)"; exit 1; }
if skopeo copy -q --remove-signatures --src-tls-verify=false "$R:dev-unsigned" "dir:$t/unsigned" >/dev/null 2>&1; then
  echo "The unsigned :dev-unsigned image is still accepted"; exit 1
fi
echo "Signed image accepted, unsigned image rejected, global default untouched"
