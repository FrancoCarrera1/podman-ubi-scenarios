#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
buildah rm tools08 micro08 >/dev/null 2>&1
for i in $(podman images --format '{{.Repository}}:{{.Tag}}' \
             --filter reference='localhost/tools08' --filter reference='localhost/micro08' \
             --filter reference='localhost/layers08'); do
  podman rmi -f "$i" >/dev/null 2>&1
done
# Untagged build-cache leftovers of the layers08 builds, leaf first
for _ in 1 2 3 4 5; do
  ids=$(for i in $(podman images -a -q --filter dangling=true); do
          podman history --no-trunc --format '{{.CreatedBy}}' "$i" 2>/dev/null | grep -q '/opt/agent' && echo "$i"
        done)
  [ -n "$ids" ] || break
  podman rmi -f $ids >/dev/null 2>&1
done
rm -rf /root/labs/08
true
