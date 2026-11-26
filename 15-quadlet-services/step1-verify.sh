#!/bin/bash
id student >/dev/null 2>&1 || { echo "User student does not exist yet: wait for the setup to finish"; exit 1; }
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
as_student() {
  ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
}

[ "$(loginctl show-user student -p Linger --value 2>/dev/null)" = yes ] \
  || { echo "Linger is off for student: enable it with loginctl as root"; exit 1; }
[ -S "/run/user/$SU/bus" ] || { echo "student's user manager is not running yet (no /run/user/$SU/bus)"; exit 1; }
as_student systemctl --user show-environment >/dev/null 2>&1 \
  || { echo "systemctl --user cannot reach student's manager yet, give it a second"; exit 1; }
echo "Linger is on and student's systemd user manager is running"
