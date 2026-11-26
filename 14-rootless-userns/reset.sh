#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
STATE=/var/lib/podman-ubi-labs
if id student >/dev/null 2>&1; then
  SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
  as_student() {
    ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
  }
  for c in lab14-sleeper lab14-u1001 lab14-keepid; do as_student podman rm -f -v -t 0 "$c" >/dev/null 2>&1; done
  rm -rf "$SH/labs/14"
  if [ -f "$STATE/student-created-by-14" ]; then
    loginctl disable-linger student 2>/dev/null
    loginctl terminate-user student 2>/dev/null
    systemctl stop "user@$SU.service" 2>/dev/null
    pkill -KILL -u student 2>/dev/null; sleep 1
    userdel -r student >/dev/null 2>&1 || { sleep 2; pkill -KILL -u student; userdel -r student >/dev/null 2>&1; }
    rm -f "$STATE/student-created-by-14"
  fi
fi
rm -f /etc/profile.d/lab14-student-env.sh
rm -rf /root/labs/14
rmdir "$STATE" 2>/dev/null
true
