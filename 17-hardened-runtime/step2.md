# Drop identity and privileges

First look at what the current container gets by default:

```
podman exec hardened-agent grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
```{{exec}}

It runs as root (`Uid: 0`), its capability sets are not empty, and `NoNewPrivs` is `0`.
You can't add flags to a running container, so **recreate** `hardened-agent`. Keep
everything from step 1 and add:

- user and group `1000:1000`
- **no** Linux capabilities at all
- the `no-new-privileges` security option
- give the existing `hardened-workspace` volume to the new UID, so the agent can still
  write `/workspace` (your `notes.txt` from step 1 must survive)

Check inside: `Uid` is 1000, `CapEff` and `CapBnd` are all zeros, `NoNewPrivs` is `1`.

<details><summary>Hint</summary>

`podman rm -f hardened-agent` removes the container but leaves the volume alone.

The flags are `--user 1000:1000`, `--cap-drop=ALL` and `--security-opt no-new-privileges`.
The volume's files belong to root from step 1. The `:U` volume option makes Podman chown
the volume to the container's user: `-v hardened-workspace:/workspace:U`.

Why drop capabilities if the user isn't root anyway? `CapEff` would already be 0 for UID
1000, but the **bounding set** (`CapBnd`) is the ceiling a process could regain, for
example through a setuid binary. `--cap-drop=ALL` lowers that ceiling to zero, and
`no-new-privileges` stops setuid and file capabilities from taking effect at all.

</details>

<details><summary>Solution</summary>

```bash
podman exec hardened-agent grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
podman rm -f -t 0 hardened-agent

podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:U \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
podman exec hardened-agent sh -c 'id; cat /workspace/notes.txt; echo more >> /workspace/notes.txt'
podman inspect hardened-agent --format 'user={{.Config.User}} caps={{.EffectiveCaps}}'
```

</details>
