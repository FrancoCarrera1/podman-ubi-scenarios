#!/bin/bash
set -euo pipefail
podman run --rm localhost/greeter:1.0 Harbor > /root/labs/05/override.json
cat /root/labs/05/override.json
podman run --rm --entrypoint id localhost/greeter:1.0 > /root/labs/05/id.txt
cat /root/labs/05/id.txt
podman run --rm localhost/greeter:1.0 id
podman ps -a --filter ancestor=localhost/greeter:1.0
