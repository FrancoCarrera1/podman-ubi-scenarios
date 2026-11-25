#!/bin/bash
set -euo pipefail
podman pull registry.access.redhat.com/ubi10/ubi \
            registry.access.redhat.com/ubi10/ubi-minimal \
            registry.access.redhat.com/ubi10/ubi-micro
podman images --filter reference='registry.access.redhat.com/ubi10/*'
