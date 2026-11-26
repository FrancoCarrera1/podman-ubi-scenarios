# Done: Tags, Digests and Skopeo

You can now:

- Tag a release with semver + immutable commit tag + moving `latest`
- Capture a manifest digest and pull/run **by digest**
- Mark exactly one registry insecure in `/etc/containers/registries.conf.d/` instead of
  sprinkling `--tls-verify=false`
- Mirror a multi-arch base image with `skopeo copy --all` (digest preserved)
- List and delete tags, and know that deleting a tag deletes the manifest behind it

## Why it matters for Harbor

| You did | In Harbor |
|---------|-----------|
| `team/agent-tools:{1.0.0,sha-...,latest}` | Same strategy inside a **project**; add a **tag immutability rule** for `*.*.*` and `sha-*` so nobody can overwrite them |
| Ran by `@sha256:...` | Deploy the agent sandbox by digest; Harbor shows the digest, **Trivy** scan report and **cosign/sigstore signatures** per artifact |
| `skopeo copy --all` into `mirror/` | A **proxy-cache project** for `registry.access.redhat.com` (pull-through: `harbor.example.com/rh-cache/ubi10/ubi-micro`) or a scheduled **replication rule** |
| `skopeo delete` + manual rollback of `latest` | Delete the artifact (UI/API), **tag retention** policies for old builds, then run **garbage collection** |
| `insecure = true` for one host | Never needed with Harbor: install its CA in `/etc/containers/certs.d/` (scenario 10) |

Try `skopeo list-tags` and `skopeo copy` against a project on <https://demo.goharbor.io>.

## Cheat-sheet

```bash
podman build -t R:1.0.0 -t R:sha-3f9c2ab -t R:latest .
podman push --digestfile d.txt R:1.0.0
skopeo inspect --no-tags --format '{{.Digest}}' docker://R:1.0.0
podman run --rm R@sha256:...
skopeo list-tags docker://R
skopeo copy --all docker://SRC:tag docker://DST:tag          # mirror, keeps index digest
skopeo copy docker://R@sha256:... docker://R:latest           # retag remotely
skopeo delete docker://R:tag                                  # deletes the manifest!
# /etc/containers/registries.conf.d/50-x.conf: [[registry]] location="host:port" insecure=true
```
