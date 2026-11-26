#!/bin/bash
set -euo pipefail
cd /root/labs/07
podman save --format oci-archive -o /root/labs/07/hello07-1.0.oci.tar localhost/hello07:1.0
tar -tf /root/labs/07/hello07-1.0.oci.tar | head
# Simulate the "other machine": remove the container and the image, then load the archive
podman rm -f -t 0 hello07
podman rmi localhost/hello07:1.0
podman load -i /root/labs/07/hello07-1.0.oci.tar
podman images --filter reference='localhost/hello07'
podman run -d --name hello07 -p 8700:8080 localhost/hello07:1.0
sleep 1
curl -s http://localhost:8700/
