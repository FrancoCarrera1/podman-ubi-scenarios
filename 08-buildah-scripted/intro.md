# Scripted Builds with Buildah

`podman build` uses **Buildah** internally. You can also call Buildah directly
and build an image step by step from a shell script. Each `Containerfile` instruction has a
`buildah` command:

| Containerfile | buildah | Notes |
|---------------|---------|-------|
| `FROM img` | `buildah from --name wc img` | creates a *working container* `wc` |
| `RUN cmd` | `buildah run wc -- cmd` | |
| `COPY src dst` | `buildah copy wc src dst` | |
| `LABEL` `ENV` `USER` `EXPOSE` `ENTRYPOINT` `CMD` `WORKDIR` | `buildah config --label/--env/--user/--port/--entrypoint/--cmd/--workingdir wc` | metadata only |
| (end of file) | `buildah commit wc IMAGE` | **one** new layer for all the changes |
| none | `buildah mount wc` | the container's root filesystem as a host directory |

```
 buildah from ──► working container ──► run / copy / config ... ──► commit ──► image
                     │
                     └── buildah mount ──► /var/lib/containers/storage/overlay/.../merged
                                            (write files from the HOST, with host tools)
```

Why script a build? You can use loops, conditionals and secrets from the CI environment, and you
can put files into images that have **no shell or package manager at all**, like `ubi-micro`.
Working containers appear in `buildah containers` (and `podman ps -a --external`).

**Why it matters for Harbor and agent sandboxes:** CI pipelines that build the sandbox image often
generate parts of it, such as a policy file, a tool allow-list or CA certificates. They inject those
straight into the root filesystem with `buildah mount`, without adding tools to the image that the
agent could later misuse.

Your files are in `/root/labs/08`.
