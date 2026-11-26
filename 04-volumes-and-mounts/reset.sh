#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v -t 0 app04 bind04 >/dev/null 2>&1
podman volume rm -f notes04 notes04-restore >/dev/null 2>&1
rm -rf /root/labs/04
true
