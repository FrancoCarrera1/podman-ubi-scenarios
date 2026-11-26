#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
podman rm -f -v -t 0 ticker flaky >/dev/null 2>&1
rm -rf /root/labs/02
true
