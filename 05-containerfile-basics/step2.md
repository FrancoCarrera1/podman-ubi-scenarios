# Add the app as a non-root user

Extend the same Containerfile (keep everything from step 1) so the image runs the app:

1. `WORKDIR /app`
2. copy `greet.sh` from the build context into `/app/`, owned by **UID 1001, group 0**
   (`COPY --chown`)
3. switch to `USER 1001`
4. `EXPOSE 8080` (documentation for whoever runs the image)
5. `ENTRYPOINT ["/app/greet.sh"]` and `CMD ["world"]` (exec form, JSON arrays)

Rebuild with the **same tag** `localhost/greeter:1.0` and run it without arguments. You
should get `{"greeting":"Hello, world!","uid":"1001","workdir":"/app"}`.

Run `podman images -a`: the previous build is still there as `<none>`. Rebuilding a tag
moves the tag, it does not delete the old image.

<details><summary>Hint</summary>

Group 0 (`root` group, not the root *user*) is the OpenShift/UBI convention: files owned by
`1001:0` stay usable when a platform starts the container under a random UID in group 0.

```
podman image inspect --format 'user={{.Config.User}} workdir={{.Config.WorkingDir}} entrypoint={{.Config.Entrypoint}} cmd={{.Config.Cmd}} ports={{.Config.ExposedPorts}}' localhost/greeter:1.0
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cat > /root/labs/05/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest

LABEL org.opencontainers.image.title="greeter" \
      org.opencontainers.image.version="1.0" \
      org.opencontainers.image.source="https://git.example.com/platform/greeter"

RUN microdnf install -y jq && microdnf clean all

WORKDIR /app
COPY --chown=1001:0 greet.sh /app/greet.sh
USER 1001
EXPOSE 8080
ENTRYPOINT ["/app/greet.sh"]
CMD ["world"]
EOF
podman build -t localhost/greeter:1.0 /root/labs/05
podman run --rm localhost/greeter:1.0
podman image inspect --format 'user={{.Config.User}} workdir={{.Config.WorkingDir}} entrypoint={{.Config.Entrypoint}} cmd={{.Config.Cmd}} ports={{.Config.ExposedPorts}}' localhost/greeter:1.0
```

</details>
