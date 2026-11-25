#!/bin/bash
for v in ubi ubi-minimal ubi-micro; do
  if ! podman image exists "registry.access.redhat.com/ubi10/$v:latest"; then
    echo "Image registry.access.redhat.com/ubi10/$v is not pulled yet"; exit 1
  fi
done
echo "All three UBI variants are present"
