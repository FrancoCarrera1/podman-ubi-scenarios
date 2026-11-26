#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman pod rm -f -t 0 s13-web >/dev/null 2>&1
podman rm -f -v -t 0 s13-backend s13-agent s13-web-httpd s13-web-sidecar >/dev/null 2>&1
podman network rm -f s13-appnet s13-sandbox >/dev/null 2>&1
rm -rf /root/labs/13
true
