# Done: First Contact

You can now:

- Pick the right UBI variant (`ubi`, `ubi-minimal`, `ubi-micro`, `ubi-init`)
- Use fully qualified image names instead of short names
- Inspect remote images and digests with `skopeo` before pulling
- Run throwaway containers with `--rm`

**Why it matters for Harbor:** a digest (`sha256:...`) identifies one exact image, while a
tag like `latest` can be moved. When you ship agent sandbox images to Harbor, the team
will deploy by digest, or at least verify it. You'll practise that in scenario 11.

```bash
podman pull registry.access.redhat.com/ubi10/ubi-minimal
skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-init
podman run --rm registry.access.redhat.com/ubi10/ubi-minimal cat /etc/redhat-release
```
