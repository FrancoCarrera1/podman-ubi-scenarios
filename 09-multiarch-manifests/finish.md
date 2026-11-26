# Done: Multi-arch Manifests

You can now:

- Build one Containerfile for several platforms into a manifest list
- Pin a base image by its manifest-list digest, so every platform builds from the same release
- Use `TARGETPLATFORM`/`BUILDPLATFORM` and know which steps need QEMU emulation
- Push a list with `--all`, and inspect or run a specific platform with `--override-arch` / `--platform`

**Why it matters for Harbor and agent sandboxes:** the agent sandbox has to run on developers' Macs
and on the amd64 fleet under one name. Harbor stores the list as one artifact with one
digest. Sign *that* digest (scenario 12) and both platforms are covered. Faster builds
for the foreign arch: cross-compile in a native builder stage
(`FROM --platform=$BUILDPLATFORM ...go-toolset` + `GOARCH=${TARGETARCH}`) instead of emulating, or build
each platform on a native runner and join them with `podman manifest create` + `add`.

```bash
podman build --platform linux/amd64,linux/arm64 --manifest localhost/app:1.0 .
podman manifest inspect localhost/app:1.0
podman manifest push --all localhost/app:1.0 docker://REGISTRY/team/app:1.0
skopeo inspect --no-tags --raw docker://REGISTRY/team/app:1.0 | jq '.manifests[].platform'
skopeo inspect --no-tags --override-arch arm64 docker://REGISTRY/team/app:1.0
podman run --rm --platform linux/arm64 --pull=always REGISTRY/team/app:1.0
podman manifest rm localhost/app:1.0          # removes the list, not the images in it
```
