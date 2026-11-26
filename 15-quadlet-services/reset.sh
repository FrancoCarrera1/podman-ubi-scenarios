#!/bin/bash
# Local-only (labctl / tests): undo everything this scenario creates.
STATE=/var/lib/podman-ubi-labs
if id student >/dev/null 2>&1; then
  SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
  as_student() {
    ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
  }
  if [ -S "/run/user/$SU/bus" ]; then
    as_student systemctl --user stop lab15-web.service lab15-network.service >/dev/null 2>&1
  fi
  rm -f "$SH/.config/containers/systemd/lab15-web.container" "$SH/.config/containers/systemd/lab15.network"
  [ -S "/run/user/$SU/bus" ] && as_student systemctl --user daemon-reload >/dev/null 2>&1
  as_student podman rm -f -v -t 0 lab15-web >/dev/null 2>&1
  as_student podman network rm -f systemd-lab15 >/dev/null 2>&1
  rm -rf "$SH/labs/15"
  if [ -f "$STATE/student-created-by-15" ]; then
    loginctl disable-linger student 2>/dev/null
    loginctl terminate-user student 2>/dev/null
    systemctl stop "user@$SU.service" 2>/dev/null
    pkill -KILL -u student 2>/dev/null; sleep 1
    userdel -r student >/dev/null 2>&1 || { sleep 2; pkill -KILL -u student; userdel -r student >/dev/null 2>&1; }
    rm -f "$STATE/student-created-by-15"
  elif [ ! -f "$STATE/linger-was-on-15" ]; then
    loginctl disable-linger student 2>/dev/null
  fi
  rm -f "$STATE/linger-was-on-15"
fi
rm -f /etc/profile.d/lab15-student-env.sh
rm -rf /root/labs/15
rmdir "$STATE" 2>/dev/null
true
