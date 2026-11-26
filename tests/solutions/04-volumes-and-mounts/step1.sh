#!/bin/bash
set -euo pipefail
podman volume create notes04
podman volume inspect notes04
podman run -d --name app04 -v notes04:/data registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec app04 sh -c 'echo "written by the first app04" > /data/notes.txt'
podman rm -f app04
podman run -d --name app04 -v notes04:/data registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec app04 cat /data/notes.txt
