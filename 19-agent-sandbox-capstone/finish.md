# Done: You Shipped an Agent Sandbox

You built the team's sandbox from Containerfile to running service, and showed that it
holds: a signed image pinned by digest, a hardened non-root agent, and a doorman as its
only way out.

## From this lab to the real setup

| In this lab | In production |
|-------------|---------------|
| `capstone-harbor-standin` (`registry:2`, plain HTTP) | **Harbor** with TLS, a private project `sandbox` |
| you ran `podman push` from a shell | the CI pipeline pushes with a Harbor **robot account** that can only push to `sandbox`. People and CI push images. The agent never holds registry credentials. |
| sigstore key in `/root/labs/19/signing/` | CI's signing key in a secret store. The public key goes to `/etc/pki/containers/` on every VM through config management. |
| `policy.json` entry for `localhost:9900` | an entry for `harbor.example.com/sandbox` requiring `sigstoreSigned`, **plus** Harbor's own signature enforcement on the project, so unsigned images can't be pulled at all |
| (not in the lab) | **Trivy** in Harbor: scan on push, and block pulls above a severity threshold |
| `Image=...@sha256:...` in the Quadlet file | the same: version bumps arrive as a reviewed change to the digest |
| `capstone-proxy` + allow-list directory | the doorman. The allow-list lives in git and is reloaded with `podman kill --signal HUP capstone-proxy`. |
| this VM | a dedicated Podman VM. On Macs that's a `podman machine` created with explicit `-v` mounts (only a projects directory), so the default `/Users` share is gone. |
| `capstone-agent` | one per developer. T3, Claude Code or Codex run inside it via `podman exec -it capstone-agent ...` |
| `capstone-workspace` volume | the developer's checkout. The agent commits, and a human reviews and pushes. |

Two more things before production:

- **The one credential.** The agent needs a model API key. Give it a dedicated,
  spend-limited key through a Podman secret (`Secret=` in Quadlet), and never SSH keys,
  git push tokens or cloud credentials.
- **`$HOME`.** With `ReadOnly=true`, the agent's home directory is read-only, and the
  CLIs keep their settings in `~/.claude` and `~/.codex`. Add
  `Volume=capstone-agent-home.volume:/home/agent`. Build the image with
  `--build-arg INSTALL_AGENT_CLIS=true` in CI, where npm egress is allowed.

## The same sandbox with `podman kube play`

On a Mac you might prefer YAML (run it against the Podman machine). In a pod, all
containers share one network namespace, so the proxy and the agent must be **separate
pods** on the two networks. Containers on a Podman network can reach a pod by its name
(`egress-proxy`).

```yaml
# proxy.yaml     podman kube play --network sandbox-egress --network sandbox-internal proxy.yaml
apiVersion: v1
kind: Pod
metadata: {name: egress-proxy}
spec:
  containers:
  - name: squid
    image: localhost/capstone/egress-proxy:1.0
    securityContext:
      readOnlyRootFilesystem: true
      allowPrivilegeEscalation: false
      capabilities: {drop: [ALL]}
    volumeMounts: [{name: allowlist, mountPath: /etc/squid/allowlist, readOnly: true}]
  volumes:
  - {name: allowlist, hostPath: {path: /srv/sandbox/allowlist, type: Directory}}
---
# agent.yaml     podman kube play --network sandbox-internal agent.yaml
apiVersion: v1
kind: Pod
metadata: {name: agent-sandbox}
spec:
  containers:
  - name: agent
    image: harbor.example.com/sandbox/agent-sandbox@sha256:...
    env:
    - {name: HTTPS_PROXY, value: "http://egress-proxy:3128"}
    - {name: https_proxy, value: "http://egress-proxy:3128"}
    securityContext:
      runAsUser: 1000
      runAsGroup: 1000
      readOnlyRootFilesystem: true
      allowPrivilegeEscalation: false
      capabilities: {drop: [ALL]}
    resources: {limits: {memory: 2Gi, cpu: "2"}}
    volumeMounts: [{name: workspace, mountPath: /workspace}]
  volumes:
  - {name: workspace, persistentVolumeClaim: {claimName: agent-workspace}}
```

## Cheat-sheet

```bash
skopeo generate-sigstore-key --output-prefix KEY --passphrase-file PASS
podman push --sign-by-sigstore-private-key KEY.private --sign-passphrase-file PASS \
  --digestfile image.digest REGISTRY/REPO:TAG
jq --arg k KEY.pub '.transports.docker["REGISTRY"] = [{"type":"sigstoreSigned","keyPath":$k}]' \
  /etc/containers/policy.json                        # review, then write it back with cat >
/usr/libexec/podman/quadlet -dryrun                  # lint Quadlet files
systemctl daemon-reload && systemctl start capstone-agent.service
podman inspect capstone-agent --format '{{.ImageName}}'      # ...@sha256: the pinned digest
podman exec -it capstone-agent bash                  # where the developer starts the agent
podman logs capstone-proxy | grep TCP_DENIED         # who tried to go where
```
