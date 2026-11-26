# Run it with Quadlet, pinned by digest

Make the sandbox a real system service, the way it will run in each developer's VM.
Create these **rootful** Quadlet files in `/etc/containers/systemd/`:

| File | Content |
|------|---------|
| `capstone-internal.network` | an **internal** network |
| `capstone-egress.network` | an ordinary network |
| `capstone-workspace.volume` | the agent's workspace volume |
| `capstone-proxy.container` | `localhost/capstone/egress-proxy:1.0`, container name `capstone-proxy`, on **both** networks, guest list dir `/root/labs/19/proxy/allowlist` mounted read-only on `/etc/squid/allowlist`, read-only root, no capabilities, no new privileges |
| `capstone-agent.container` | your image **by digest**: `localhost:9900/sandbox/agent-sandbox@sha256:...`, container name `capstone-agent`, on the internal network **only**, `User=agent`, read-only root, `/tmp` tmpfs, the volume on `/workspace`, no capabilities, no new privileges, a PID limit, the proxy variables pointing at `http://capstone-proxy:3128`, and `Requires=`/`After=` on the proxy service |

Then reload systemd and start `capstone-agent.service`. The proxy should start with it.

<details><summary>Hint</summary>

The `[Container]` keys you need all exist in Podman 4.9: `Image`, `ContainerName`,
`Network` (it can repeat; `Network=capstone-internal.network` points at the Quadlet
network), `Volume`, `User`, `ReadOnly=true`, `Tmpfs=/tmp`, `DropCapability=ALL`,
`NoNewPrivileges=true`, `PidsLimit`, `Environment`. Anything without a key goes
into `PodmanArgs=`, for example `PodmanArgs=--memory=2g --cpus=2`.

Quadlet adds a `systemd-` prefix to the network and volume names: `systemd-capstone-internal`.
`[Install] WantedBy=multi-user.target` starts the units at boot. Generated units can't
be `systemctl enable`d.

Write the agent unit with an **unquoted** heredoc so the shell fills in
`$(cat /root/labs/19/agent-sandbox.digest)`. If the image isn't in local storage,
starting the service pulls it, and `policy.json` checks the signature at that moment.

Check the generated units before you start them, and read the journal if a start fails:

```
/usr/libexec/podman/quadlet -dryrun
```{{exec}}

```
journalctl -u capstone-agent.service -u capstone-proxy.service --no-pager | tail -20
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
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
```

</details>
