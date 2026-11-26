# Lock the filesystem

An agent needs exactly two writable places: scratch space, and the project it works on.
Everything else (the OS, its tools, its own config) should be immutable.

1. Create a named volume `hardened-workspace`. This is the agent's project directory.
2. Start a long-running container named **`hardened-agent`** from
   `registry.access.redhat.com/ubi10/ubi-minimal` running `sleep infinity`, with:
   - a read-only root filesystem
   - a tmpfs on `/tmp` (try limiting it to `64m`)
   - the volume mounted on `/workspace`
3. Prove it from the inside with `podman exec`:
   - `touch /usr/bin/backdoor` **fails**
   - writing to `/tmp` and to `/workspace` **works**

<details><summary>Hint</summary>

`--read-only`, `--tmpfs PATH[:options]` and `-v VOLUME:PATH` are all `podman run` flags.
In Podman, `--read-only` already mounts small tmpfs filesystems on `/tmp`, `/var/tmp` and
`/run` (`--read-only-tmpfs=true`). Writing `--tmpfs` yourself makes it explicit and lets
you set its size and mode.

```
podman exec hardened-agent touch /usr/bin/backdoor
```{{exec}}

```
podman exec hardened-agent df -h / /tmp /workspace
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman volume create hardened-workspace
podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent touch /usr/bin/backdoor || echo "good: the image is read-only"
podman exec hardened-agent touch /tmp/scratch
podman exec hardened-agent sh -c 'echo "agent was here" > /workspace/notes.txt'
podman inspect hardened-agent --format 'ReadonlyRootfs={{.HostConfig.ReadonlyRootfs}}'
```

</details>
