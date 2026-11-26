#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v -t 0 hello07 >/dev/null 2>&1
for i in $(podman images --format '{{.Repository}}:{{.Tag}}' --filter reference='localhost/hello07'); do
  podman rmi -f "$i" >/dev/null 2>&1
done
# Untagged build-cache leftovers (the builder stage chain), leaf first
for _ in 1 2 3 4 5 6 7 8; do
  ids=$(for i in $(podman images -a -q --filter dangling=true); do
          podman history --no-trunc --format '{{.CreatedBy}}' "$i" 2>/dev/null | grep -q -- '-o hello07' && echo "$i"
        done)
  [ -n "$ids" ] || break
  podman rmi -f $ids >/dev/null 2>&1
done
rm -rf /root/labs/07
true
