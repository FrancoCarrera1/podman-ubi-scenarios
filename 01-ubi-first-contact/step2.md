# Inspect an image without pulling it

`skopeo` talks to registries directly. It can read an image's labels, layers and digest
**without downloading it**, which is how you check an image before trusting it (and later,
how you'll check what's sitting in Harbor).

1. Use `skopeo inspect` on `docker://registry.access.redhat.com/ubi10/ubi-init:latest`.
2. Write **only its digest** (it starts with `sha256:`) to `/root/labs/01/ubi-init.digest`.
3. Do **not** pull `ubi-init`. It must not appear in `podman images`.

<details><summary>Hint</summary>

`skopeo inspect` prints JSON. Either pipe it to `jq -r .Digest` or use
`--format '{{.Digest}}'`. Also try `skopeo inspect --config ...` to see the default
command and user baked into the image.

</details>

<details><summary>Solution</summary>

```bash
skopeo inspect --no-tags --format '{{.Digest}}' \
  docker://registry.access.redhat.com/ubi10/ubi-init:latest > /root/labs/01/ubi-init.digest
cat /root/labs/01/ubi-init.digest
```

</details>
