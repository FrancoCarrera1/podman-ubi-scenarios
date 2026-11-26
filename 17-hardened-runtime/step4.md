# Go fully offline

Some agent jobs don't need the network at all: reviewing a diff, running unit tests on
code that's already vendored, summarising a repository. For those, the safest network
is **no network**. Nothing can be exfiltrated if no packets can leave.

Your `hardened-agent` can still reach anything on the internet. Check it:

```
podman exec hardened-agent curl -sS -o /dev/null -w '%{http_code}\n' https://registry.access.redhat.com/v2/
```{{exec}}

Start a second container named **`offline-agent`**, an offline reviewer:

- every hardening flag from steps 1 to 3 (read-only root, `/tmp` tmpfs, UID 1000, no
  capabilities, no new privileges, the same limits)
- **no network** at all
- the `hardened-workspace` volume on `/workspace`, but **read-only**: a reviewer reads
  the code and never changes it

Prove it: only `lo` exists in `/sys/class/net`, `curl` fails, `cat /workspace/notes.txt`
works and writing to `/workspace` fails.

<details><summary>Hint</summary>

`--network none` gives the container its own network namespace with only the loopback
interface. Append `:ro` to the volume: `-v hardened-workspace:/workspace:ro`.
You don't need `:U` here, because step 2 already gave the files to UID 1000.

When the agent *does* need the internet (to call `api.anthropic.com`), `none` is too
strict. Scenario 18 adds the middle ground: an internal network whose only way out is
an allow-list proxy.

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name offline-agent \
  --network none \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:ro \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  --pids-limit 128 \
  --memory 512m \
  --cpus 1 \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec offline-agent ls /sys/class/net
podman exec offline-agent cat /workspace/notes.txt
podman exec offline-agent curl -sS --max-time 5 https://registry.access.redhat.com/v2/ || echo "good: no network"
podman exec hardened-agent curl -sS --max-time 10 -o /dev/null -w 'hardened-agent (default network): HTTP %{http_code}\n' https://registry.access.redhat.com/v2/
```

</details>
