# Done: Containerfile Basics

You can now:

- Write a Containerfile on `ubi10/ubi-minimal` and build it with `podman build -t`
- Install packages with `microdnf` and clean the cache in the same layer
- Label images with OCI keys (`org.opencontainers.image.title/version/source`)
- Use `WORKDIR`, `COPY --chown=1001:0` and a non-root `USER`
- Explain `EXPOSE` (documentation) and `ENTRYPOINT` vs `CMD` (fixed program vs default args)
- Verify a build with `podman image inspect --format`

**Why it matters for Harbor / agent sandboxes:** Harbor shows OCI labels in its UI and
policies can match on them, so `title`, `version` and `source` tell the team what an image is
and where it came from. That becomes your provenance trail before you add signatures in
scenario 12. An agent sandbox must never run as root: `USER 1001` plus files owned by
`1001:0` is the baseline that scenarios 14 and 17 harden further. A fixed `ENTRYPOINT` with
overridable `CMD` is how a sandbox image always starts the same supervisor while the
caller chooses the task.

```dockerfile
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
LABEL org.opencontainers.image.title="greeter" org.opencontainers.image.version="1.0" \
      org.opencontainers.image.source="https://git.example.com/platform/greeter"
RUN microdnf install -y jq && microdnf clean all
WORKDIR /app
COPY --chown=1001:0 greet.sh /app/greet.sh
USER 1001
EXPOSE 8080
ENTRYPOINT ["/app/greet.sh"]
CMD ["world"]
```

```bash
podman build -t localhost/greeter:1.0 /root/labs/05
podman image inspect --format '{{.Config.User}} {{json .Config.Entrypoint}} {{json .Config.Cmd}}' localhost/greeter:1.0
podman run --rm localhost/greeter:1.0 Harbor            # replaces CMD
podman run --rm --entrypoint id localhost/greeter:1.0   # replaces ENTRYPOINT
```
