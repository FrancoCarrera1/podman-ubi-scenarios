#!/bin/bash
for c in lab16-agent-web lab16-agent-probe; do
  [ "$(podman container inspect "$c" --format '{{.State.Running}}' 2>/dev/null)" = true ] \
    || { echo "Container $c is not running: fix /root/labs/16/agent-stack.yaml and play it"; exit 1; }
done
code=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' http://localhost:9690/ 2>/dev/null)
case $code in 200|403) ;; *) echo "http://localhost:9690/ returned '${code:-nothing}': which port does httpd-24 listen on?"; exit 1 ;; esac
podman logs lab16-agent-probe 2>/dev/null | grep -Eqx '200|403' \
  || { echo "The probe has not reached Apache yet (podman logs lab16-agent-probe shows only 000)"; exit 1; }
echo "Both containers run, the probe reaches Apache and port 9690 answers"
