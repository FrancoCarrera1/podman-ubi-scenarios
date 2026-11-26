#!/bin/bash
t=/root/labs/04/notes04.tar
tar -tf "$t" 2>/dev/null | grep -qE '(^|/)notes\.txt$' \
  || { echo "$t is missing or does not contain notes.txt (podman volume export notes04 --output $t)"; exit 1; }
src=$(podman volume inspect --format '{{.Mountpoint}}' notes04 2>/dev/null) \
  || { echo "The original volume notes04 is gone; redo step 1"; exit 1; }
dst=$(podman volume inspect --format '{{.Mountpoint}}' notes04-restore 2>/dev/null) \
  || { echo "No volume named notes04-restore yet"; exit 1; }
cmp -s "$src/notes.txt" "$dst/notes.txt" \
  || { echo "notes04-restore does not contain the same notes.txt as notes04 (podman volume import)"; exit 1; }
echo "notes04 exported to a tar and restored into notes04-restore"
