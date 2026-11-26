#!/bin/bash
d=/root/labs/03
want_ip=$(podman inspect --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web03 2>/dev/null)
[ -n "$want_ip" ] || { echo "web03 is not running (needed for this step)"; exit 1; }
got_ip=$(tr -d '[:space:]' < $d/web03.ip 2>/dev/null)
[ "$got_ip" = "$want_ip" ] || { echo "$d/web03.ip should contain web03's IP ($want_ip), it has '${got_ip}'"; exit 1; }
grep -q ':8300' $d/web03.port 2>/dev/null \
  || { echo "$d/web03.port should hold the output of podman port web03 (with ...:8300)"; exit 1; }
want_env=$(podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' cfg03 2>/dev/null | grep '^APP_' | sort)
[ -n "$want_env" ] || { echo "cfg03 is missing or has no APP_ variables (redo step 2)"; exit 1; }
got_env=$(grep -v '^[[:space:]]*$' $d/cfg03.env 2>/dev/null | sort)
[ "$got_env" = "$want_env" ] \
  || { echo "$d/cfg03.env should list exactly cfg03's APP_* variables as KEY=value lines"; exit 1; }
echo "IP, port mapping and env extracted with inspect templates"
