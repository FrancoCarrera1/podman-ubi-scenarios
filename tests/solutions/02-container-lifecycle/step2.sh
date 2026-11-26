#!/bin/bash
set -euo pipefail
podman exec ticker cat /etc/hostname > /root/labs/02/hostname.txt
podman ps --filter name=ticker --format '{{.ID}} {{.Names}}'
podman cp /root/labs/02/note.txt ticker:/tmp/note.txt
podman exec ticker cat /tmp/note.txt
podman cp ticker:/tmp/ticks.log /root/labs/02/ticks.log
wc -l /root/labs/02/ticks.log
