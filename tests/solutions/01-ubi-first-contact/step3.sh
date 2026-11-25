#!/bin/bash
set -euo pipefail
podman run --rm registry.access.redhat.com/ubi10/ubi-minimal cat /etc/redhat-release > /root/labs/01/release.txt
cat /root/labs/01/release.txt
podman run --rm registry.access.redhat.com/ubi10/ubi-micro ls /usr/bin/dnf /usr/bin/microdnf || echo "no package manager in ubi-micro"
podman ps -a
