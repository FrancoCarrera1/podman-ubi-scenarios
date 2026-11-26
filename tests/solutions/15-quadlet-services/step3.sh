#!/bin/bash
set -euo pipefail
runuser -l student <<'AS_STUDENT'
set -e
podman ps --format '{{.ID}} {{.Names}} {{.Status}}'
podman kill lab15-web
sleep 3
for _ in $(seq 1 30); do
  [ "$(systemctl --user is-active lab15-web.service)" = active ] && curl -fsS http://localhost:9580/ && break
  sleep 1
done
systemctl --user show lab15-web.service -p NRestarts
podman ps --format '{{.ID}} {{.Names}} {{.Status}}'
journalctl --user -u lab15-web.service -n 5 --no-pager || true
AS_STUDENT
loginctl show-user student -p Linger
curl -fsS http://localhost:9580/
