# Assemble a working container

Build the small "agent tools" image by hand, starting from `ubi-minimal`:

1. Create a working container named **`tools08`** from
   `registry.access.redhat.com/ubi10/ubi-minimal`.
2. Install `jq` in it with `microdnf`, using `--nodocs`, and clean the package cache afterwards.
3. Copy `/root/labs/08/agent-check.sh` into it as **`/usr/local/bin/agent-check`**,
   executable.
4. Try it: run `/usr/local/bin/agent-check` inside the working container.

Leave the working container in place. You'll configure and commit it in the next step.

<details><summary>Hint</summary>

`buildah run` needs `--` before the command if the command has its own options:
`buildah run tools08 -- microdnf install -y jq`.

`buildah copy` takes `--chmod 0755` (and `--chown`), just like `COPY` in a Containerfile.

```
buildah containers
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/08
buildah from --name tools08 registry.access.redhat.com/ubi10/ubi-minimal
buildah run tools08 -- microdnf install -y --nodocs --setopt=install_weak_deps=0 jq
buildah run tools08 -- microdnf clean all
buildah copy --chmod 0755 tools08 agent-check.sh /usr/local/bin/agent-check
buildah run tools08 -- /usr/local/bin/agent-check
buildah containers
```

</details>
