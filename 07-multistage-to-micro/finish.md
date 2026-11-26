# Done: Multi-stage Builds to ubi-micro

You can now:

- Split building and running into stages, and `COPY --from=builder` only the result
- Work with the UBI builder images' conventions (uid 1001, `/opt/app-root/src`)
- Ship a static binary on `ubi-micro` as a non-root user
- Build a single stage with `--target` (useful for debugging and test stages)
- Move images without a registry as OCI archives

**Why it matters for Harbor and agent sandboxes:** the final image holds the binary and a
small RHEL userland, and nothing else. Harbor's scan has very little to report, the image moves
quickly across the fleet, and a compromised process finds no compiler, no `git` and no package manager.
The agent sandbox capstone uses this same pattern for its helper tools.

**Production note:** Red Hat's Go toolchain uses OpenSSL through cgo to provide FIPS-validated
crypto. `CGO_ENABLED=0` turns that off. If you need FIPS, build with cgo and run on
`ubi-minimal` (which has OpenSSL) instead of a static binary on micro.

```bash
podman build -t localhost/hello07:1.0 .                    # all stages, final one tagged
podman build --target builder -t localhost/hello07:builder .
podman images --format '{{.Repository}}:{{.Tag}} {{.Size}}'
podman top CONTAINER user huser pid comm                  # who is the process, really?
podman save --format oci-archive -o img.oci.tar IMAGE
podman load -i img.oci.tar
skopeo copy oci-archive:img.oci.tar docker://REGISTRY/REPO:TAG   # straight to a registry
```
