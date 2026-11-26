#!/bin/bash
set -euo pipefail
D=$(cat /root/labs/19/agent-sandbox.digest)
mkdir -p /etc/containers/systemd
cd /etc/containers/systemd

cat > capstone-internal.network <<'EOF'
[Network]
Internal=true
EOF

cat > capstone-egress.network <<'EOF'
[Network]
EOF

cat > capstone-workspace.volume <<'EOF'
[Volume]
EOF

cat > capstone-proxy.container <<'EOF'
[Unit]
Description=Egress allow-list proxy (the doorman)

[Container]
Image=localhost/capstone/egress-proxy:1.0
ContainerName=capstone-proxy
Network=capstone-egress.network
Network=capstone-internal.network
Volume=/root/labs/19/proxy/allowlist:/etc/squid/allowlist:ro,Z
ReadOnly=true
DropCapability=ALL
NoNewPrivileges=true

[Service]
Restart=always

[Install]
WantedBy=multi-user.target
EOF

cat > capstone-agent.container <<EOF
[Unit]
Description=AI agent sandbox
Requires=capstone-proxy.service
After=capstone-proxy.service

[Container]
Image=localhost:9900/sandbox/agent-sandbox@${D}
ContainerName=capstone-agent
Network=capstone-internal.network
User=agent
ReadOnly=true
Tmpfs=/tmp
Volume=capstone-workspace.volume:/workspace
DropCapability=ALL
NoNewPrivileges=true
PidsLimit=512
PodmanArgs=--memory=2g --cpus=2
Environment=HTTPS_PROXY=http://capstone-proxy:3128 https_proxy=http://capstone-proxy:3128
Environment=HTTP_PROXY=http://capstone-proxy:3128 http_proxy=http://capstone-proxy:3128
Environment=NO_PROXY=localhost,127.0.0.1 no_proxy=localhost,127.0.0.1

[Service]
Restart=always
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

/usr/libexec/podman/quadlet -dryrun > /dev/null
systemctl daemon-reload
systemctl start capstone-agent.service
systemctl is-active capstone-proxy.service capstone-agent.service
podman ps --filter name=capstone- --format '{{.Names}}  {{.Image}}  {{.Status}}'
