#!/bin/bash
id student >/dev/null 2>&1 || { echo "User student does not exist yet: wait for the setup to finish"; exit 1; }
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
as_student() {
  ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
}
want_map=$(as_student podman unshare cat /proc/self/uid_map | awk '{print $1, $2, $3}')
f="$SH/labs/14/uid_map.txt"
[ -s "$f" ] || { echo "$f is missing: save the output of podman unshare cat /proc/self/uid_map"; exit 1; }
got_map=$(awk 'NF {print $1, $2, $3}' "$f")
[ "$got_map" = "$want_map" ] || { echo "$f does not match student's real uid_map ($(echo "$want_map" | tr '\n' ';'))"; exit 1; }
start=$(awk '$1 == 1 {print $2}' <<<"$want_map")
f2="$SH/labs/14/uid1001.txt"
[ -s "$f2" ] || { echo "$f2 is missing: which host UID does container UID 1001 become?"; exit 1; }
got=$(tr -d '[:space:]' < "$f2")
[ "$got" = "$((start + 1000))" ] || { echo "$f2 says $got; hint: container UID 1 = host UID $start"; exit 1; }
echo "uid_map recorded; container UID 1001 = host UID $got"
