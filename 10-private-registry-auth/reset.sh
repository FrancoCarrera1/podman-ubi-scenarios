#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v s10-registry >/dev/null 2>&1
podman logout localhost:9000 >/dev/null 2>&1
for f in /run/containers/0/auth.json /run/user/0/containers/auth.json /root/.config/containers/auth.json; do
  [ -f "$f" ] && podman logout --authfile "$f" localhost:9000 >/dev/null 2>&1
done
# Images that only carry localhost:9000 names are ours: delete them. Untag anything else.
podman images --format json | jq -r --arg p 'localhost:9000/' '.[]
  | ((.Names // []) + (.RepoDigests // [])) as $n
  | select(any($n[]; startswith($p)))
  | if all($n[]; startswith($p)) then .Id else ($n[] | select(startswith($p))) end' \
  | sort -u | xargs -r podman rmi -f >/dev/null 2>&1
rm -rf /etc/containers/certs.d/localhost:9000 /root/labs/10
rmdir /etc/containers/certs.d 2>/dev/null
true
