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
podman kill --signal HUP egress-proxy
```

`SIGHUP` is Squid's "reconfigure" signal. Sending it from the host needs nothing
inside the proxy. You may see `podman exec egress-proxy squid -k reconfigure` in guides;
on hardened hosts (Ubuntu's AppArmor profile, all capabilities dropped) that fails with
`failed to send signal 1 ... Permission denied`, because the exec'd process is not
allowed to signal the container's PID 1.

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
podman kill --signal HUP egress-proxy
sleep 2

podman exec sandboxed-agent curl -sS -o /dev/null -w 'after: CONNECT %{http_connect}, HTTP %{http_code}\n' https://api.github.com/
podman ps --filter name=egress-proxy --format '{{.Names}} up {{.RunningFor}}'
```

</details>
