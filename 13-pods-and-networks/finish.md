# Done: Pods and Networks

You can now:

- Create user-defined networks with DNS and reach containers **by name**
- Build an `--internal` network and prove nothing inside can leave it
- Dual-home a container with `podman network connect`
- Group containers in a **pod** that shares `localhost` and publishes ports once

## Why it matters for Harbor / agent sandboxes

| You did | Where it shows up |
|---------|-------------------|
| `s13-appnet` with DNS | Harbor's services (core, registry, db, redis, jobservice, trivy, portal) run on one user-defined network and call each other by name; only `nginx` publishes a port |
| `s13-sandbox --internal` | The agent sandbox network. The agent can't pull from the internet, so images and packages must come through **Harbor** (proxy-cache projects for `registry.access.redhat.com` and friends) |
| Dual-homed `s13-backend` | The single allowed exit. In scenario 18 that's an egress **allow-list proxy**, so the agent reaches only approved hosts (your Harbor, an LLM API) |
| Pod with a sidecar on `localhost` | Pattern for a sandbox + its proxy/log shipper, and it maps 1:1 to a Kubernetes pod (`podman kube generate`, scenario 16) |

Run `podman pull demo.goharbor.io/...` from a container on `s13-sandbox` and it fails. That's the
point: open exactly one path to your registry, never the whole internet.

## Cheat-sheet

```bash
podman network create NET                 # DNS on by default
podman network create --internal NET      # no route out
podman network connect NET CONTAINER      # add a leg to a running container
podman network inspect NET --format '{{.DNSEnabled}} {{.Internal}}'
podman pod create --name POD -p 9300:8080
podman run -d --pod POD --name C IMAGE
podman ps --pod
podman pod rm -f POD
```
