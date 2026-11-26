#!/bin/bash
id student >/dev/null 2>&1 || { echo "User student does not exist yet: wait for the setup to finish"; exit 1; }
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
as_student() {
  ( cd "$SH" && runuser -u student -- env HOME="$SH" XDG_RUNTIME_DIR="/run/user/$SU" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SU/bus" "$@" )
}
if podman container exists lab14-sleeper 2>/dev/null; then
  echo "lab14-sleeper exists in ROOT's store: remove it (podman rm -f lab14-sleeper) and run it as student"; exit 1
fi
read -r running pid < <(as_student podman container inspect lab14-sleeper --format '{{.State.Running}} {{.State.Pid}}' 2>/dev/null)
[ "${running:-}" = true ] || { echo "No running container lab14-sleeper in student's store (run it as student)"; exit 1; }
owner=$(stat -c %u "/proc/$pid" 2>/dev/null)
[ "$owner" = "$SU" ] || { echo "Container PID $pid runs as host UID $owner, expected student ($SU)"; exit 1; }
f="$SH/labs/14/huser.txt"
[ -s "$f" ] || { echo "$f is missing: save the host user of the container's root process there"; exit 1; }
got=$(tr -d '[:space:]' < "$f")
[ "$got" = student ] || [ "$got" = "$SU" ] \
  || { echo "$f says '$got', but container root runs on the host as student ($SU)"; exit 1; }
echo "lab14-sleeper runs rootless: container root is host user student ($SU)"
