# Tags, Digests and Skopeo

A **tag** is a movable name. A **digest** is the SHA-256 of the image manifest, so it can never
point at different content. Ship images with a tagging strategy that gives humans readable
names *and* gives deployments something immutable to pin:

| Tag | Example | Moves? | Who uses it |
|-----|---------|--------|-------------|
| semver | `1.0.0` | should not (Harbor can enforce it) | humans, release notes |
| git SHA | `sha-3f9c2ab` | never | CI, traceability back to the commit |
| moving | `latest` | every release | dev boxes, quick tests |
| **digest** | `@sha256:9b1e...` | **cannot** | production, agent sandboxes, policies |

```
.../team/agent-tools:1.0.0        ─┐
.../team/agent-tools:sha-3f9c2ab  ─┼─▶ manifest sha256:aaaa...  (1.0.0 content)
.../team/agent-tools:latest       ─┘ ─ ─ ▶ after the next release: sha256:bbbb... (1.0.1)
```

`skopeo` is the registry Swiss-army knife: inspect, `copy` between registries (no local
storage), `list-tags`, `delete`. It's also how you seed and check Harbor from scripts.

| In this lab | In Harbor |
|-------------|-----------|
| plain-HTTP `registry:2` on `localhost:9100` | Always HTTPS (scenario 10); insecure only for throwaway labs |
| `skopeo copy --all` ubi-micro into `mirror/` | A **proxy-cache project** (pulls through and caches `registry.access.redhat.com`), or a **replication rule** that copies on a schedule |
| `skopeo delete` a tag | Delete the artifact in the UI/API, then Harbor **garbage collection** frees the blobs |
| Not overwriting `1.0.0` by discipline | **Tag immutability rules** per project (`1.*` cannot be pushed twice) |

You can run the same `skopeo` commands against the public demo at <https://demo.goharbor.io>.

Your working directory is `/root/labs/11`. Setup created `image/Containerfile` (takes
`--build-arg VERSION=...`) and `releases.txt` (version → commit SHA).
