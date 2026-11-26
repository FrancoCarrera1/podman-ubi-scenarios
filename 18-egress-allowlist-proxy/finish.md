# Done: Egress Allow-list Proxy

You built a doorman from UBI 10 and proved that the agent can only leave through it:

| Layer | What enforces it |
|-------|------------------|
| No direct route out | `sandbox-internal` is `--internal`: no gateway, no outside DNS |
| One way out | `egress-proxy` is the only container on both networks |
| Guest list | `acl ... dstdomain "file"` + `http_access allow` + `deny all` (first match wins) |
| Audit trail | `access_log stdio:/dev/stdout` → `podman logs egress-proxy` |
| Live changes | a bind-mounted **directory** + `podman kill --signal HUP` |
| The doorman itself | non-root `squid` user, `--read-only`, `--cap-drop=ALL` |

**Why it matters for agent sandboxes:** this is the team's design in miniature, a
long-lived agent container whose only way out is the proxy. Keep in mind what a
`CONNECT` allow-list can't do. It sees host names, not URLs or request bodies, so an
allowed host that accepts uploads is still a possible exfiltration channel. That's why
the agent gets **no valuable credentials** (humans push, not the agent), and why
the list stays short and in version control. Scenario 19 runs the same doorman and
agent from Quadlet units.

```bash
podman network create --internal sandbox-internal
podman network create sandbox-egress
podman run -d --name egress-proxy --network sandbox-egress --network sandbox-internal \
  --read-only --cap-drop=ALL --security-opt no-new-privileges \
  -v /root/labs/18/proxy/allowlist:/etc/squid/allowlist:ro,Z localhost/egress-proxy:1.0
podman run -d --name agent --network sandbox-internal \
  -e HTTPS_PROXY=http://egress-proxy:3128 -e https_proxy=http://egress-proxy:3128 ...
podman kill --signal HUP egress-proxy                  # reload after editing the allow-list
podman logs egress-proxy | grep TCP_DENIED              # who tried to go where
```
