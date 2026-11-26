# Stamp the version with ARG and read the history

Release images should say what they are. The standard label for this is
`org.opencontainers.image.version`, and Harbor shows it in the artifact view.
The version comes from CI, so you pass it in at build time with `--build-arg` instead of
hard-coding it.

1. Add `ARG VERSION=dev` to the `Containerfile`. Use it for the label
   `org.opencontainers.image.version`, and also export it to the app as
   `ENV APP_VERSION=...` (the app prints it).
2. Build with `--build-arg VERSION=1.4.2` as **`localhost/app06:1.4.2`**.
   **The `pip install` layer must still come from cache**. Where in the file you put the `ARG`
   decides whether it does.
3. Save the output of `podman history localhost/app06:1.4.2` to `/root/labs/06/history.txt`.
4. Run it as a container named **`app06`**, publishing host port **8600** to port 8080, and
   `curl http://localhost:8600/`. It should report version `1.4.2`.

<details><summary>Hint</summary>

Every `RUN` step after an `ARG` line receives that argument. When its value changes, those
`RUN` steps miss the cache. Put `ARG`/`LABEL`/`ENV` at the **end** of the file.

`podman history` lists the layers newest first. Steps with size `0B` only changed metadata.

```
podman image inspect --format '{{json .Labels}}' localhost/app06:1.4.2 | jq
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/06/app
# Build args and labels go LAST: a new version must not invalidate the pip layer
cat >> Containerfile <<'CF'
ARG VERSION=dev
LABEL org.opencontainers.image.title="app06" \
      org.opencontainers.image.version="${VERSION}"
ENV APP_VERSION=${VERSION}
CF
podman build --build-arg VERSION=1.4.2 -t localhost/app06:1.4.2 .
podman image inspect --format '{{index .Labels "org.opencontainers.image.version"}}' localhost/app06:1.4.2
podman history localhost/app06:1.4.2 > /root/labs/06/history.txt
cat /root/labs/06/history.txt
podman run -d --name app06 -p 8600:8080 localhost/app06:1.4.2
sleep 3
curl -s http://localhost:8600/
```

</details>
