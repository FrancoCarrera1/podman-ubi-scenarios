#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v -t 0 app06 >/dev/null 2>&1
for i in $(podman images --format '{{.Repository}}:{{.Tag}}' --filter reference='localhost/app06'); do
  podman rmi -f "$i" >/dev/null 2>&1
done
# Untagged build-cache leftovers of the app06 builds (e.g. after re-tagging), leaf first
for _ in 1 2 3 4 5 6 7 8; do
  ids=$(for i in $(podman images -a -q --filter dangling=true); do
          podman image inspect --format '{{.Config.Cmd}}' "$i" 2>/dev/null | grep -q 'app.py' &&
          podman history --no-trunc --format '{{.CreatedBy}}' "$i" 2>/dev/null | grep -q 'requirements.txt' && echo "$i"
        done)
  [ -n "$ids" ] || break
  podman rmi -f $ids >/dev/null 2>&1
done
rm -rf /root/labs/06
true
