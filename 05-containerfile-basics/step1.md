# Base image, packages and labels

Create `/root/labs/05/Containerfile` that:

1. starts `FROM registry.access.redhat.com/ubi10/ubi-minimal:latest`
2. sets three OCI labels:
   - `org.opencontainers.image.title` = `greeter`
   - `org.opencontainers.image.version` = `1.0`
   - `org.opencontainers.image.source` = any URL of your choice (where the source would live)
3. installs `jq` with `microdnf` and cleans the package cache **in the same `RUN`**

Build it from `/root/labs/05` and tag it `localhost/greeter:1.0`. Then check that `jq`
works in the image and look at all its labels. Notice the ones inherited from Red Hat's base.

<details><summary>Hint</summary>

`microdnf install -y jq && microdnf clean all` in one `RUN`: if you clean in a separate
`RUN`, the cache is already baked into the previous layer and the image stays big.
A `LABEL` can set several keys with `\` line continuations.

```
podman image inspect --format '{{json .Labels}}' localhost/greeter:1.0 | jq
podman run --rm localhost/greeter:1.0 jq --version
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
EOF
podman build -t localhost/greeter:1.0 /root/labs/05
podman run --rm localhost/greeter:1.0 jq --version
podman image inspect --format '{{json .Labels}}' localhost/greeter:1.0 | jq
```

</details>
