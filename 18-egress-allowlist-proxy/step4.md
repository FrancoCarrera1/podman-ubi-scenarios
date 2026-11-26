# Add a guest without restarting

The team wants the agent to read issues and pull requests through the GitHub REST API,
`https://api.github.com/`. Right now the doorman refuses it:

```
podman exec sandboxed-agent curl -sS -o /dev/null https://api.github.com/
```{{exec}}

1. Add **`api.github.com`** (exactly that host, not all of `github.com`) to the guest
   list on the host.
2. Make Squid re-read its configuration **without restarting the container**. Other
   developers' agents have connections open through it.
3. Check from `sandboxed-agent` that `api.github.com` now gets through, and that
   `example.com` is still refused.

<details><summary>Hint</summary>

The allow-list directory is bind-mounted, so editing
`/root/labs/18/proxy/allowlist/domains.txt` on the host changes it in the container
immediately. Squid, however, reads it only at start-up and on reconfigure:

```
podman exec egress-proxy squid -k reconfigure
```

`squid -k` finds the running Squid through the PID file (`/tmp/squid.pid`).
`podman kill --signal HUP egress-proxy` works as well.

Keep the list as narrow as you can. Every allowed host that **accepts uploads** is a
possible way to exfiltrate data. An injected prompt could include an attacker's token,
for example, and push your code to their repository through the API.

</details>

<details><summary>Solution</summary>

```bash
podman exec sandboxed-agent curl -sS -o /dev/null https://api.github.com/ || echo "before: refused"

cat >> /root/labs/18/proxy/allowlist/domains.txt <<'EOF'
# GitHub REST API (read issues and PRs)
api.github.com
EOF
podman exec egress-proxy squid -k reconfigure
sleep 2

podman exec sandboxed-agent curl -sS -o /dev/null -w 'after: CONNECT %{http_connect}, HTTP %{http_code}\n' https://api.github.com/
podman ps --filter name=egress-proxy --format '{{.Names}} up {{.RunningFor}}'
```

</details>
