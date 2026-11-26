#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
for c in $(podman ps -aq --filter ancestor=localhost/greeter:1.0); do podman rm -f -v -t 0 "$c"; done >/dev/null 2>&1
podman rmi -f localhost/greeter:1.0 >/dev/null 2>&1
# older builds of the same tag and build-cache layers carry the greeter label
ids=$(podman images -aq --filter label=org.opencontainers.image.title=greeter 2>/dev/null | sort -u)
[ -n "$ids" ] && podman rmi -f $ids >/dev/null 2>&1
rm -rf /root/labs/05
true
