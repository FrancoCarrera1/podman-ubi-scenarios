#!/bin/bash
set -euo pipefail
cd /root/labs/08
buildah from --name tools08 registry.access.redhat.com/ubi10/ubi-minimal
buildah run tools08 -- microdnf install -y --nodocs --setopt=install_weak_deps=0 jq
buildah run tools08 -- microdnf clean all
buildah copy --chmod 0755 tools08 agent-check.sh /usr/local/bin/agent-check
buildah run tools08 -- /usr/local/bin/agent-check
buildah containers
