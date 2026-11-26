#!/bin/bash
st=$(podman inspect --format '{{.State.Status}} {{.ImageName}}' ticker 2>/dev/null) \
  || { echo "No container named ticker yet (podman run -d --name ticker ...)"; exit 1; }
case $st in
  "running registry.access.redhat.com/ubi10/ubi-minimal"*) ;;
  running*) echo "ticker must run registry.access.redhat.com/ubi10/ubi-minimal, it runs: ${st#running }"; exit 1 ;;
  *) echo "ticker is not running (state: ${st%% *}); check podman logs ticker"; exit 1 ;;
esac
n=$(podman logs ticker 2>/dev/null | grep -c '^tick [0-9][0-9]:[0-9][0-9]:[0-9][0-9]$')
[ "$n" -ge 3 ] || { echo "ticker has only $n 'tick HH:MM:SS' log lines; check the loop, or wait a few seconds"; exit 1; }
f=/root/labs/02/last5.log
[ -s "$f" ] || { echo "$f is missing or empty"; exit 1; }
lines=$(wc -l < "$f"); ticks=$(grep -c '^tick [0-9:]*$' "$f")
[ "$lines" = 5 ] && [ "$ticks" = 5 ] \
  || { echo "$f should hold exactly 5 'tick ...' lines, it has $lines lines ($ticks ticks); use --tail 5"; exit 1; }
echo "ticker is running and you captured its last 5 log lines"
