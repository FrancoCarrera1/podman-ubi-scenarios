#!/bin/bash
id student >/dev/null 2>&1 || { echo "User student does not exist yet: wait for the setup to finish"; exit 1; }
SU=$(id -u student); SH=$(getent passwd student | cut -d: -f6)
f="$SH/labs/14/shared/from-container.txt"
[ -e "$f" ] || { echo "$f does not exist yet: write it from inside a container"; exit 1; }
owner=$(stat -c %u "$f")
[ "$owner" = "$SU" ] || { echo "$f is owned by host UID $owner, not student ($SU): use --userns=keep-id"; exit 1; }
got=$(tr -d '[:space:]' < "$f")
[ "$got" = "$SU" ] || { echo "$f contains '$got', expected the in-container 'id -u' to be $SU (that is what keep-id does)"; exit 1; }
echo "With keep-id the container ran as UID $SU and the file on the host belongs to student"
