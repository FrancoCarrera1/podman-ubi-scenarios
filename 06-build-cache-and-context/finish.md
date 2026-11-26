# Done: Build Cache and Context

You can now:

- Keep secrets, `.git` and junk out of images with `.containerignore`
- Order instructions so dependency layers are reused and only the source layer is rebuilt
- Pass versions in with `ARG` / `--build-arg`, and place them so they don't break the cache
- Read an image's layers and their instructions with `podman history`

**Why it matters for Harbor and agent sandboxes:** a layer can't be changed after it is pushed.
A token that reached a layer stays in every copy of that image, in Harbor, in mirrors and
in caches, so the only fix is to rotate the token. The agent sandbox image will be rebuilt often (new tools,
CVE fixes). With good layer order those rebuilds are fast, and clients only pull the layers that
changed. The `org.opencontainers.image.version` label is what Harbor and scanners show
next to each artifact.

```bash
cat .containerignore                      # .git  .env  *.env  __pycache__/ ...
podman build --build-arg VERSION=1.4.2 -t localhost/app06:1.4.2 .
podman build --no-cache -t IMAGE .        # force a full rebuild (e.g. to pick up security updates)
podman history IMAGE                      # layers, sizes, creating instruction
podman image inspect --format '{{json .Labels}}' IMAGE | jq
podman run --rm --entrypoint ls IMAGE -A /opt/app-root/src   # audit what you shipped
```
