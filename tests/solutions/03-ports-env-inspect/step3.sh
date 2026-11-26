#!/bin/bash
set -euo pipefail
podman inspect --format '{{.NetworkSettings.IPAddress}}' web03 > /root/labs/03/web03.ip
curl -s "http://$(cat /root/labs/03/web03.ip):8080/"
podman port web03 > /root/labs/03/web03.port
podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' cfg03 | grep '^APP_' > /root/labs/03/cfg03.env
cat /root/labs/03/web03.ip /root/labs/03/web03.port /root/labs/03/cfg03.env
podman inspect --format 'user={{.Config.User}} mounts={{json .Mounts}} ports={{.HostConfig.PortBindings}}' web03
