#!/bin/bash
img=localhost/greeter:1.0
podman image exists $img || { echo "Image $img does not exist yet (podman build -t $img /root/labs/05)"; exit 1; }
lab() { podman image inspect --format "{{index .Labels \"org.opencontainers.image.$1\"}}" $img; }
[ "$(lab title)" = greeter ] || { echo "label org.opencontainers.image.title should be 'greeter', is '$(lab title)'"; exit 1; }
[ "$(lab version)" = 1.0 ] || { echo "label org.opencontainers.image.version should be '1.0', is '$(lab version)'"; exit 1; }
[ -n "$(lab source)" ] || { echo "label org.opencontainers.image.source is missing"; exit 1; }
podman run --rm --entrypoint jq $img --version >/dev/null 2>&1 \
  || { echo "jq is not installed in $img (microdnf install -y jq)"; exit 1; }
echo "greeter:1.0 is built on ubi-minimal with jq and OCI labels"
