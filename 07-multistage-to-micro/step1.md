# Write a two-stage Containerfile

Create `/root/labs/07/Containerfile` with two stages:

1. **builder**: `FROM registry.access.redhat.com/ubi10/go-toolset AS builder`. Copy in
   `go.mod` and `main.go` and compile a **static** binary with `CGO_ENABLED=0 go build ...`.
   Copy `go.mod` (and run `go mod download`) *before* copying the source, as you learned in scenario 06.
2. **runtime**: `FROM registry.access.redhat.com/ubi10/ubi-micro`. `COPY --from=builder` only the
   binary to `/usr/local/bin/hello07`, run as **`USER 1001`**, expose 8080 and make the binary
   the `ENTRYPOINT`.

Build it as **`localhost/hello07:1.0`**.

<details><summary>Hint</summary>

The builder's working directory is already `/opt/app-root/src` and it runs as uid 1001, so
`COPY main.go ./` and `go build -o hello07 .` put the binary at `/opt/app-root/src/hello07`.

`-trimpath -ldflags="-s -w"` removes local paths and debug symbols, which makes the binary smaller and reproducible.
Use the exec (JSON) form `ENTRYPOINT ["/usr/local/bin/hello07"]`, so no shell sits between the
container runtime and your process.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/07
cat > Containerfile <<'CF'
# ---- build stage: full Go toolchain, runs as uid 1001 in /opt/app-root/src
FROM registry.access.redhat.com/ubi10/go-toolset AS builder
COPY go.mod ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o hello07 .

# ---- runtime stage: no compiler, no package manager, not root
FROM registry.access.redhat.com/ubi10/ubi-micro
COPY --from=builder /opt/app-root/src/hello07 /usr/local/bin/hello07
USER 1001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/hello07"]
CF
podman build -t localhost/hello07:1.0 .
podman image inspect --format 'user={{.Config.User}} entrypoint={{.Config.Entrypoint}}' localhost/hello07:1.0
```

</details>
