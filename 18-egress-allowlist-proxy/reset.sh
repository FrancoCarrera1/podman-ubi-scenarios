#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
for c in sandboxed-agent egress-proxy; do podman rm -f -v -i -t 0 "$c" >/dev/null 2>&1; done
for n in sandbox-internal sandbox-egress; do podman network rm -f "$n" >/dev/null 2>&1; done
podman rmi -f localhost/egress-proxy:1.0 >/dev/null 2>&1
rm -rf /root/labs/18
true
