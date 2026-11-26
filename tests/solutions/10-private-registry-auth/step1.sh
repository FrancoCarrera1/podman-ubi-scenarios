#!/bin/bash
set -euo pipefail
cd /root/labs/10/certs
openssl req -x509 -newkey rsa:4096 -sha256 -days 365 -nodes \
  -keyout ca.key -out ca.crt -subj "/CN=Lab10 Root CA" \
  -addext basicConstraints=critical,CA:TRUE -addext keyUsage=critical,keyCertSign,cRLSign
openssl req -newkey rsa:2048 -sha256 -nodes \
  -keyout server.key -out server.csr -subj "/CN=localhost"
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -days 365 -sha256 -out server.crt \
  -extfile <(printf "subjectAltName=DNS:localhost,IP:127.0.0.1\nextendedKeyUsage=serverAuth\n")
openssl verify -CAfile ca.crt server.crt
podman run --rm --entrypoint htpasswd registry.access.redhat.com/ubi10/httpd-24 \
  -Bbn robot-ci "$(cat /root/labs/10/robot-ci.password)" > /root/labs/10/auth/htpasswd
cat /root/labs/10/auth/htpasswd
