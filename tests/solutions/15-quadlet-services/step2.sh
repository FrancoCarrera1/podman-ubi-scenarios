#!/bin/bash
set -euo pipefail
runuser -l student <<'AS_STUDENT'
set -e
cat > ~/.config/containers/systemd/lab15.network <<'UNIT'
[Network]
Label=course=podman-ubi
UNIT
cat > ~/.config/containers/systemd/lab15-web.container <<'UNIT'
[Unit]
Description=Lab 15 web server (rootless Quadlet)

[Container]
ContainerName=lab15-web
Image=registry.access.redhat.com/ubi10/python-312-minimal:latest
Exec=python3 -m http.server 8080 --directory /var/www/html
Network=lab15.network
PublishPort=9580:8080
Volume=%h/labs/15/html:/var/www/html:Z

[Service]
Restart=always

[Install]
WantedBy=default.target
UNIT
QUADLET=$(readlink -f /usr/lib/systemd/user-generators/podman-user-generator)
echo "quadlet is $QUADLET"
"$QUADLET" -dryrun -user
systemctl --user daemon-reload
systemctl --user start lab15-web.service
systemctl --user is-active lab15-web.service
for _ in $(seq 1 30); do curl -fsS http://localhost:9580/ && break; sleep 1; done
curl -fsS http://localhost:9580/
AS_STUDENT
