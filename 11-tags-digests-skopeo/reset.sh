#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v s11-registry >/dev/null 2>&1
rm -f /etc/containers/registries.conf.d/50-lab11-insecure.conf
rmdir /etc/containers/registries.conf.d 2>/dev/null
# Images that only carry localhost:9100 names are ours: delete them. Untag anything else.
podman images --format json | jq -r --arg p 'localhost:9100/' '.[]
  | ((.Names // []) + (.RepoDigests // [])) as $n
  | select(any($n[]; startswith($p)))
  | if all($n[]; startswith($p)) then .Id else ($n[] | select(startswith($p))) end' \
  | sort -u | xargs -r podman rmi -f >/dev/null 2>&1
rm -rf /root/labs/11
true
