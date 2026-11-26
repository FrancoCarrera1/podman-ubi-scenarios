# Configure and commit the image

Set the metadata a Containerfile would set, then commit:

1. With `buildah config` on `tools08`, set:
   - labels `org.opencontainers.image.title=tools08` and `org.opencontainers.image.version=1.0`
   - environment variable `AGENT_MODE=sandbox`
   - user **`1001`**, working directory `/tmp`, exposed port `8080`
   - entrypoint `["/usr/local/bin/agent-check"]`, and clear the inherited `CMD` (`/bin/bash`)
2. Commit it as **`localhost/tools08:1.0`**. Remove the working container when you're done
   (`buildah commit --rm` does both).
3. Inspect it with `buildah inspect` and `podman image inspect`, then
   `podman run --rm localhost/tools08:1.0`. It should report uid 1001 and mode `sandbox`.

<details><summary>Hint</summary>

`buildah config --help` lists the options. `--cmd ''` clears the command.
Several options can go in one `buildah config` call. Each call only changes metadata.

`buildah commit` creates **one** layer, however many `run`/`copy` calls you made.
Compare:

```
podman image inspect --format '{{len .RootFS.Layers}}' registry.access.redhat.com/ubi10/ubi-minimal localhost/tools08:1.0
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
buildah config \
  --label org.opencontainers.image.title=tools08 \
  --label org.opencontainers.image.version=1.0 \
  --env AGENT_MODE=sandbox \
  --user 1001 \
  --workingdir /tmp \
  --port 8080 \
  --entrypoint '["/usr/local/bin/agent-check"]' \
  --cmd '' \
  tools08
buildah commit --rm tools08 localhost/tools08:1.0
buildah inspect --type image --format '{{.OCIv1.Config.User}} {{.OCIv1.Config.Entrypoint}}' localhost/tools08:1.0
podman image inspect --format '{{json .Config.Labels}}' localhost/tools08:1.0 | jq
podman run --rm localhost/tools08:1.0
```

</details>
