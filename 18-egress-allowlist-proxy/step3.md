# Put an agent behind the proxy

Run the agent stand-in **`sandboxed-agent`** (`ubi-minimal`, `sleep infinity`):

- on **`sandbox-internal` only**
- with the proxy variables pointing at `http://egress-proxy:3128`. Set both the
  upper-case and lower-case spellings, and exclude `localhost` with `NO_PROXY`.
- hardened as in scenario 17: read-only root, UID 1000, no capabilities, no new privileges

Then attack your own sandbox from the inside with `podman exec sandboxed-agent curl ...`:

| Test | Expected |
|------|----------|
| `https://registry.access.redhat.com/v2/` | a real HTTP status (200 or 401), via the proxy |
| `https://example.com/` | `CONNECT tunnel failed, response 403` |
| `--noproxy '*' https://registry.access.redhat.com/v2/` | fails: no DNS, no route |

Finally, read the proxy's audit trail with `podman logs egress-proxy`.

<details><summary>Hint</summary>

Containers on the same Podman network (with DNS enabled, the default for networks you
create) resolve each other **by container name**. That's why `egress-proxy` works as
a hostname.

Why both spellings? Tools disagree. curl ignores upper-case `HTTP_PROXY` on purpose (the
"httpoxy" attack), while other tools read only the upper-case names. Node.js-based agents
such as Claude Code honour `HTTPS_PROXY`.

Don't rely on the variables alone: a hostile process can unset them. The real wall is
the *internal network*, and the bypass test proves it.

```
podman logs egress-proxy | grep -E 'TCP_(TUNNEL|DENIED)'
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
P=http://egress-proxy:3128
podman run -d --name sandboxed-agent \
  --network sandbox-internal \
  -e HTTPS_PROXY=$P -e https_proxy=$P -e HTTP_PROXY=$P -e http_proxy=$P \
  -e NO_PROXY=localhost,127.0.0.1 -e no_proxy=localhost,127.0.0.1 \
  --read-only --user 1000:1000 --cap-drop=ALL --security-opt no-new-privileges \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec sandboxed-agent curl -sS -o /dev/null -w 'allowed: HTTP %{http_code}\n' https://registry.access.redhat.com/v2/
podman exec sandboxed-agent curl -sS -o /dev/null -w 'denied:  CONNECT %{http_connect}\n' https://example.com/ || true
podman exec sandboxed-agent curl -sS --max-time 5 --noproxy '*' https://registry.access.redhat.com/v2/ || echo "bypass:  blocked"
podman logs egress-proxy 2>/dev/null | grep -E 'TCP_(TUNNEL|DENIED)' | tail -3
```

</details>
