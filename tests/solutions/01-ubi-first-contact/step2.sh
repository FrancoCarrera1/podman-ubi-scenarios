#!/bin/bash
set -euo pipefail
skopeo inspect --no-tags --format '{{.Digest}}' \
  docker://registry.access.redhat.com/ubi10/ubi-init:latest > /root/labs/01/ubi-init.digest
cat /root/labs/01/ubi-init.digest
