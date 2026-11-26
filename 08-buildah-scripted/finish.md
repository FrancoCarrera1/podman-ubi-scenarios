# Done: Scripted Builds with Buildah

You can now:

- Build an image without a Containerfile: `buildah from`, `run`, `copy`, `config`, `commit`
- Set every kind of image metadata with `buildah config` and check it with `buildah inspect`
- Put files into a root filesystem that has no tools, using `buildah mount` from the host
- Control the number of layers: one per instruction (default), `--squash`, `--squash-all`, or one per `buildah commit`

**Why it matters for Harbor and agent sandboxes:** fewer, intentional layers mean smaller
pushes and a cleaner `podman history` for reviewers. Scripted builds let CI inject generated
config (policies, CA bundles, allow-lists) into a minimal sandbox image, without a shell or package
manager in it for an agent to abuse. Note the trade-off: squashing gives up layer reuse between
versions. Squash the parts that change rarely, and don't squash the parts that change on every build.

```bash
wc=$(buildah from registry.access.redhat.com/ubi10/ubi-minimal)
buildah run $wc -- microdnf install -y --nodocs jq && buildah run $wc -- microdnf clean all
buildah copy --chmod 0755 $wc script.sh /usr/local/bin/tool
buildah config --user 1001 --entrypoint '["/usr/local/bin/tool"]' --cmd '' --label k=v $wc
buildah commit --rm $wc localhost/name:tag
mnt=$(buildah mount $wc); cp file "$mnt/etc/"; buildah umount $wc   # root, or inside buildah unshare
podman build --squash ... | --squash-all ... | --layers=false ...
buildah containers / buildah rm NAME / podman ps -a --external
```
