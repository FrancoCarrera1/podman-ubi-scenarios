#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
for c in hardened-agent offline-agent; do podman rm -f -v -i -t 0 "$c" >/dev/null 2>&1; done
podman volume rm -f hardened-workspace >/dev/null 2>&1
rm -rf /root/labs/17
true
