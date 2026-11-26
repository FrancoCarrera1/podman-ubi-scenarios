# Mount a micro image and count layers

**Part 1, `buildah mount`.** `ubi-micro` has no package manager and you don't want to add tools to it.
Instead you mount its root filesystem on the host and write the file with host tools.

1. Create a working container **`micro08`** from `registry.access.redhat.com/ubi10/ubi-micro`.
2. `buildah mount` it and copy `/root/labs/08/policy.json` to **`/etc/agent/policy.json`** inside
   the mounted root filesystem. Then unmount it.
3. Configure user **1001** and the command `["cat", "/etc/agent/policy.json"]`. Commit it as
   **`localhost/micro08:1.0`** and run it.

`buildah mount` works directly here because you are **root**. Rootless users first enter
the user namespace with `buildah unshare`.

**Part 2, layer counts.** `/root/labs/08/layers/Containerfile` has three `RUN` lines. Build it
twice and compare layer counts:

4. `podman build` as **`localhost/layers08:default`**.
5. `podman build --squash` as **`localhost/layers08:squash`**.

<details><summary>Hint</summary>

`buildah mount` prints the mount point, so capture it with `mnt=$(buildah mount micro08)`.
Then use ordinary `cp`/`install`/`mkdir` on `$mnt/...`.

Count layers with:

```
podman image inspect --format '{{len .RootFS.Layers}}' registry.access.redhat.com/ubi10/ubi-micro
```{{exec}}

Default: one new layer per `RUN`/`COPY`. `--squash`: all *new* layers in one, and the base
layers stay shared. `--squash-all`: one layer in total, so nothing is shared with the base.

</details>

<details><summary>Solution</summary>

```bash
# 1. ubi-micro has no package manager: write into its root filesystem from the host
buildah from --name micro08 registry.access.redhat.com/ubi10/ubi-micro
mnt=$(buildah mount micro08)
echo "rootfs of micro08 is at $mnt"
install -d -m 0755 "$mnt/etc/agent"
install -m 0644 /root/labs/08/policy.json "$mnt/etc/agent/policy.json"
buildah umount micro08
buildah config --user 1001 --cmd '["cat", "/etc/agent/policy.json"]' \
  --label org.opencontainers.image.title=micro08 micro08
buildah commit --rm micro08 localhost/micro08:1.0
podman run --rm localhost/micro08:1.0
# 2. Layer counts: one layer per RUN by default, one new layer with --squash
cd /root/labs/08/layers
podman build -t localhost/layers08:default .
podman build --squash -t localhost/layers08:squash .
podman image inspect --format '{{len .RootFS.Layers}} layers' \
  registry.access.redhat.com/ubi10/ubi-micro localhost/layers08:default localhost/layers08:squash localhost/micro08:1.0
```

</details>
