# Containerfile Basics

So far you ran images other people built. Now you build your own: a tiny `greeter` app on
`ubi10/ubi-minimal`. A **Containerfile** (Podman's name for a Dockerfile; same syntax) is a
recipe, and `podman build` turns it into an image, one layer per filesystem-changing
instruction.

| Instruction | What it does | Changes the filesystem? |
|-------------|--------------|-------------------------|
| `FROM` | start from a base image (always fully qualified) | starts the stack |
| `LABEL` | metadata, e.g. OCI `org.opencontainers.image.*` keys | no (config only) |
| `RUN` | run a command at build time (`microdnf install ...`) | **yes**, new layer |
| `WORKDIR` | set (and create) the working directory | yes, once |
| `COPY --chown=UID:GID` | copy files from the build context, owned by UID:GID | **yes**, new layer |
| `USER` | the user the container runs as | no |
| `EXPOSE` | document which port the app listens on | no (metadata only) |
| `ENTRYPOINT` | the executable that always runs | no |
| `CMD` | default *arguments*, replaced by whatever you type after the image name | no |

```
podman run localhost/greeter:1.0  Harbor
           └──── image ────────┘  └ replaces CMD ┘
 process = ENTRYPOINT + (your args, or CMD if you gave none)
         = /app/greet.sh Harbor
```

Your build context is `/root/labs/05`. It already contains the app script, `greet.sh`.
