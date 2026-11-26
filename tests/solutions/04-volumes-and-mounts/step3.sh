#!/bin/bash
set -euo pipefail
podman volume export notes04 --output /root/labs/04/notes04.tar
tar -tvf /root/labs/04/notes04.tar
podman volume create notes04-restore
podman volume import notes04-restore /root/labs/04/notes04.tar
podman run --rm -v notes04-restore:/data:ro,Z registry.access.redhat.com/ubi10/ubi-minimal cat /data/notes.txt
