# Cap memory, CPU and processes

Several agents share one Podman VM, one per developer. A runaway `npm install`, an
endless test loop, or a deliberate fork bomb in one sandbox must not starve the others.

Recreate `hardened-agent` once more. Keep every flag from step 2 and add cgroup limits:

- at most **128** processes
- at most **512 MiB** of memory
- at most **1** CPU

Then look at the limits from inside the container, in `/sys/fs/cgroup/`
(`pids.max`, `memory.max`, `cpu.max`), and with `podman stats`.

<details><summary>Hint</summary>

The flags are `--pids-limit`, `--memory` and `--cpus`. `cpu.max` reads as
`QUOTA PERIOD`, so `100000 100000` means one full CPU.

Optional demo: watch the process limit hold. The loop tries to start 150 sleepers. It
takes about 15 seconds, because the shell keeps retrying `fork()` before it gives up with
`Resource temporarily unavailable`. Then `podman top` counts what got through. The
sleepers exit after 20 seconds.

```
podman exec hardened-agent sh -c 'for i in $(seq 150); do sleep 20 >/dev/null 2>&1 & done'
podman top hardened-agent pid | tail -n +2 | wc -l
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman rm -f -t 0 hardened-agent

podman run -d --name hardened-agent \
  --read-only \
  --tmpfs /tmp:rw,size=64m,mode=1777 \
  -v hardened-workspace:/workspace:U \
  --user 1000:1000 \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  --pids-limit 128 \
  --memory 512m \
  --cpus 1 \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity

podman exec hardened-agent sh -c 'cd /sys/fs/cgroup && grep . pids.max memory.max cpu.max'
podman stats --no-stream hardened-agent
```

</details>
