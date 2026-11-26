# Done: Ports, Env and Inspect

You can now:

- Publish a container port on the host with `-p host:container` and check it with `podman port`
- Explain why UBI runtime images listen on 8080 (unprivileged user, no root needed)
- Configure a container with `--env-file` and `-e`, knowing that `-e` wins
- Pull any field out of `podman inspect` with Go templates (`{{.Field}}`, `range`, `json`)

**Why it matters for Harbor / agent sandboxes:** the sandbox image you push to Harbor will
be generic, and each team configures it at run time with env vars (model endpoint, log
level, workspace path). But env vars are visible to anyone who can `podman inspect`, so
API keys must go in `podman secret` instead (later scenarios). And `inspect --format` is how
you will audit a running sandbox: which user, which ports, which mounts, which image digest.
Publish only what you need, and prefer `-p 127.0.0.1:PORT:PORT` for anything internal.

```bash
podman run -d --name web03 -p 8300:8080 registry.access.redhat.com/ubi10/httpd-24
podman port web03
podman run -d --name cfg03 --env-file app.env -e KEY=value IMAGE sleep infinity
podman inspect --format '{{.NetworkSettings.IPAddress}}' web03
podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' cfg03
podman inspect --format '{{.Config.User}} {{json .Mounts}} {{.HostConfig.PortBindings}}' web03
podman inspect web03 | jq '.[0].State'
```
