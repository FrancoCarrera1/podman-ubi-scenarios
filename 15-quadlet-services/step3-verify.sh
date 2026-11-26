#!/bin/bash
id student >/dev/null 2>&1 || { echo "User student does not exist yet: wait for the setup to finish"; exit 1; }
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
as_student() {
  ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
}

[ -S "/run/user/$SU/bus" ] || { echo "student's user manager is not running: is linger on (step 1)?"; exit 1; }
ush() { as_student systemctl --user show "$1" -p "$2" --value 2>/dev/null; }
n=$(ush lab15-web.service NRestarts)
[ "${n:-0}" -ge 1 ] 2>/dev/null || { echo "systemd has not restarted lab15-web.service yet (NRestarts=${n:-0}): podman kill the container"; exit 1; }
[ "$(ush lab15-web.service ActiveState)" = active ] || { echo "lab15-web.service is not active again yet, wait a moment"; exit 1; }
curl -fsS --max-time 5 http://localhost:9580/ 2>/dev/null | grep -q "Lab 15" \
  || { echo "The service restarted but http://localhost:9580/ is not answering yet"; exit 1; }
echo "systemd restarted lab15-web $n time(s) and it is serving again"
