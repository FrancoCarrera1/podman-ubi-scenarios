# Pull the three core UBI variants

Pull these three images:

- `registry.access.redhat.com/ubi10/ubi`
- `registry.access.redhat.com/ubi10/ubi-minimal`
- `registry.access.redhat.com/ubi10/ubi-micro`

Then compare their sizes with `podman images`. Notice how much smaller *micro* is.

<details><summary>Hint</summary>

`podman pull` accepts several images at once. With no tag, `:latest` is used.

```
podman images --format '{{.Repository}}:{{.Tag}}  {{.Size}}'
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman pull registry.access.redhat.com/ubi10/ubi \
            registry.access.redhat.com/ubi10/ubi-minimal \
            registry.access.redhat.com/ubi10/ubi-micro
podman images --filter reference='registry.access.redhat.com/ubi10/*'
```

</details>
