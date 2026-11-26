#!/bin/bash
[ "$(podman inspect --format '{{.State.Running}}' ticker 2>/dev/null)" = true ] \
  || { echo "ticker is not running anymore; start it again with podman start ticker"; exit 1; }
want=$(podman inspect --format '{{.Config.Hostname}}' ticker)
got=$(tr -d '[:space:]' < /root/labs/02/hostname.txt 2>/dev/null)
[ "$got" = "$want" ] || { echo "/root/labs/02/hostname.txt should contain ticker's hostname ($want), it has '${got}'"; exit 1; }
inside=$(podman exec ticker cat /tmp/note.txt 2>/dev/null)
[ "$inside" = "$(cat /root/labs/02/note.txt)" ] \
  || { echo "/tmp/note.txt inside ticker is missing or differs from the host's note.txt (podman cp HOST ticker:/tmp/note.txt)"; exit 1; }
f=/root/labs/02/ticks.log
[ -s "$f" ] || { echo "$f is missing; copy it out with podman cp ticker:/tmp/ticks.log ..."; exit 1; }
[ "$(head -1 "$f")" = "$(podman exec ticker head -1 /tmp/ticks.log)" ] \
  || { echo "$f does not look like ticker's /tmp/ticks.log (first lines differ)"; exit 1; }
echo "exec and cp in both directions worked"
