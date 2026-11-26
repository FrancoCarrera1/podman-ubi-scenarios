#!/bin/bash
mp=$(podman volume inspect --format '{{.Mountpoint}}' notes04 2>/dev/null) \
  || { echo "No volume named notes04 yet (podman volume create notes04)"; exit 1; }
[ "$(podman inspect --format '{{.State.Running}}' app04 2>/dev/null)" = true ] \
  || { echo "No running container named app04"; exit 1; }
podman inspect --format '{{range .Mounts}}{{.Name}}:{{.Destination}} {{end}}' app04 | grep -qw 'notes04:/data' \
  || { echo "app04 does not mount the volume notes04 at /data (-v notes04:/data)"; exit 1; }
podman exec app04 grep -q "written by the first app04" /data/notes.txt 2>/dev/null \
  || { echo "/data/notes.txt in app04 does not contain 'written by the first app04'"; exit 1; }
[ "$(stat -c %Y "$mp/notes.txt")" -le "$(podman inspect --format '{{.Created.Unix}}' app04)" ] \
  || { echo "notes.txt was written by the current app04; write it, then replace the container (rm + run)"; exit 1; }
echo "notes.txt survived replacing app04"
