#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
S=/var/lib/lab12
podman rm -f -v s12-registry >/dev/null 2>&1
podman images --format json | jq -r --arg p 'localhost:9200/' '.[]
  | ((.Names // []) + (.RepoDigests // [])) as $n
  | select(any($n[]; startswith($p)))
  | if all($n[]; startswith($p)) then .Id else ($n[] | select(startswith($p))) end' \
  | sort -u | xargs -r podman rmi -f >/dev/null 2>&1
if [ -d "$S" ]; then
  if [ -f "$S/policy.json.orig" ]; then cp -p "$S/policy.json.orig" /etc/containers/policy.json
  elif [ -f "$S/policy.created" ]; then rm -f /etc/containers/policy.json; fi
  if [ -f "$S/registries.d.created" ]; then rm -rf /etc/containers/registries.d
  else rm -f /etc/containers/registries.d/lab12.yaml; fi
  rm -f /etc/pki/containers/lab12.pub
  [ -f "$S/dirs.created" ] && tac "$S/dirs.created" | xargs -r rmdir 2>/dev/null
  rm -rf "$S"
else
  rm -f /etc/containers/registries.d/lab12.yaml /etc/pki/containers/lab12.pub
fi
rm -rf /root/labs/12
true
