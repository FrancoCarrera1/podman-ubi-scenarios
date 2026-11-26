# Build for two platforms into a manifest list

Look at `/root/labs/09/Containerfile`. The base is pinned to the ubi-micro **manifest-list
digest**, and `TARGETPLATFORM`/`BUILDPLATFORM` are filled in automatically by the build.

1. Build it for **`linux/amd64` and `linux/arm64`** in a single command, collecting both results
   in the manifest list **`localhost/hello09:1.0`**.
2. Inspect the list with `podman manifest inspect`. It should have one entry per platform,
   each with its own digest.

Watch the build output. One platform's `RUN` runs natively and the other runs under QEMU.

<details><summary>Hint</summary>

`podman build` accepts a comma-separated `--platform` list. Use `--manifest NAME`, not `-t`:
`-t` would just tag the last image built.

If you build again, `--manifest` *adds* to an existing list. Start over with
`podman manifest rm localhost/hello09:1.0`.

```
ls /proc/sys/fs/binfmt_misc/
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/09
cat Containerfile
podman build --platform linux/amd64,linux/arm64 --manifest localhost/hello09:1.0 .
podman manifest inspect localhost/hello09:1.0 | jq '.manifests[] | {platform, digest}'
```

</details>
