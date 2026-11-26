# Done: Container Lifecycle

You can now:

- Run named containers in the background and read their logs (`-f`, `--tail`, `--since`)
- Run extra commands in a live container with `podman exec`, and move files with `podman cp`
- Stop, start and restart a container without losing its writable layer
- Pick a restart policy (`always`, `on-failure:N`) and read `RestartCount` back
- Remove containers cleanly, and list them your way with `podman ps --format`

**Why it matters for Harbor / agent sandboxes:** an agent sandbox is a long-running,
detached container. You will tail its logs to see what the agent did, `exec` in to debug,
`cp` artifacts out for review, and give it a restart policy so a crash does not silently
stop the service. Everything an agent writes inside the container is lost on `rm`, which is
great for throwaway sandboxes and bad for data you want to keep (scenario 04).

```bash
podman run -d --name ticker --restart=always registry.access.redhat.com/ubi10/ubi-minimal sh -c '...'
podman logs -f --tail 20 --since 5m ticker
podman exec -it ticker bash
podman cp ./file ticker:/tmp/file && podman cp ticker:/tmp/out.log .
podman stop ticker && podman start ticker && podman restart ticker
podman inspect --format '{{.RestartCount}} {{.HostConfig.RestartPolicy.Name}}' ticker
podman ps -a --format '{{.Names}}\t{{.Image}}\t{{.Status}}'
podman rm -f ticker
```
