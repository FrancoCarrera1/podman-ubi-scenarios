#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
# The pulled ubi10/httpd-24 image is kept: it is shared with later scenarios.
podman rm -f -v -t 0 web03 cfg03 >/dev/null 2>&1
rm -rf /root/labs/03
true
