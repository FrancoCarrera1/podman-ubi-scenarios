# Mirror a base image and retire a bad release

**Mirror.** Your sandbox images build `FROM ubi-micro`. Mirroring the base image into your
own registry means builds keep working when the upstream is slow or unreachable, and you
control when the base changes.

1. Use `skopeo copy --all` to copy `registry.access.redhat.com/ubi10/ubi-micro:latest` to
   **`localhost:9100/mirror/ubi-micro:latest`**. `--all` copies every architecture *and*
   keeps the multi-arch index, so **the digest stays identical to upstream**. Compare them.
   Add `--remove-signatures`: this mirror can't store Red Hat's sigstore signatures (you set
   that up in scenario 12).
2. `skopeo list-tags` the mirror.

**Retire.** 1.0.1 turned out to be broken.

3. `skopeo delete` the tag `team/agent-tools:1.0.1`, then list the tags again. Surprise:
   `sha-8d41e07` and `latest` are gone too. A registry deletes **manifests** (digests), not
   tags, and every tag pointing at that manifest goes with it.
4. Roll `latest` back to 1.0.0 by copying the pinned digest to the `latest` tag
   (registry-to-registry, nothing pulled locally).

<details><summary>Hint</summary>

```
skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-micro:latest
```{{exec}}

To retag inside a registry: `skopeo copy docker://REPO@sha256:... docker://REPO:latest`.
Deleting only marks things deleted; `registry garbage-collect` (Harbor: GC job) frees disk.

</details>

<details><summary>Solution</summary>

```bash
skopeo copy --all --remove-signatures \
  docker://registry.access.redhat.com/ubi10/ubi-micro:latest \
  docker://localhost:9100/mirror/ubi-micro:latest
skopeo inspect --no-tags --format '{{.Digest}}' docker://registry.access.redhat.com/ubi10/ubi-micro:latest
skopeo inspect --no-tags --format '{{.Digest}}' docker://localhost:9100/mirror/ubi-micro:latest
skopeo list-tags docker://localhost:9100/mirror/ubi-micro
skopeo delete docker://localhost:9100/team/agent-tools:1.0.1
skopeo list-tags docker://localhost:9100/team/agent-tools
skopeo copy "docker://localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)" \
  docker://localhost:9100/team/agent-tools:latest
skopeo list-tags docker://localhost:9100/team/agent-tools
```

</details>
