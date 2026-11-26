#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v -t 0 -v registry09 >/dev/null 2>&1
podman manifest rm localhost/hello09:1.0 >/dev/null 2>&1
# Every per-platform image built or pulled here carries the hello09 title label
for _ in 1 2 3; do
  ids=$(podman images -a -q --filter label=org.opencontainers.image.title=hello09 | sort -u)
  [ -n "$ids" ] || break
  podman rmi -f $ids >/dev/null 2>&1
done
# Untagged build-cache leftovers (the RUN layer), leaf first
for _ in 1 2 3 4 5; do
  ids=$(for i in $(podman images -a -q --filter dangling=true); do
          podman history --no-trunc --format '{{.CreatedBy}}' "$i" 2>/dev/null | grep -q '/etc/build-info' && echo "$i"
        done)
  [ -n "$ids" ] || break
  podman rmi -f $ids >/dev/null 2>&1
done
rm -rf /root/labs/09
true
