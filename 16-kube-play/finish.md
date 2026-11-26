# Done: Kube YAML

You can now:

- Generate Kubernetes YAML from a running pod (`podman kube generate`)
- Recreate pods, ConfigMaps and volumes from YAML (`podman kube play`), and apply changes
  with `--replace`
- Tear it all down with `podman kube down`, knowing that named volumes survive
- Debug a YAML by reading pull errors, `podman pod ps` and container logs

| | Quadlet (scenario 15) | `podman kube play` YAML |
|---|---|---|
| Lives in | unit files on the Linux host / in the podman machine VM | one file in the repo |
| Start it | `systemctl --user start` | `podman kube play --replace agent.yaml` |
| Restart on crash, start at boot | systemd does it | `restartPolicy` while Podman runs; no boot start on its own |
| Works the same from a Mac | only inside `podman machine ssh` | yes, the Mac `podman` client talks to the VM |

**Why it matters for the agent sandbox:** the sandbox definition (image digest from
Harbor, workspace volume, env from a ConfigMap, later the hardening options) can live in
the repo as `agent.yaml`. Every developer runs the same `podman kube play --replace
agent.yaml`, Mac or Linux. You can still put it under systemd on a Linux server with a
`agent.kube` Quadlet unit (`Yaml=agent.yaml`) that plays the very same file.

```bash
podman kube generate POD -f pod.yaml
podman kube play pod.yaml
podman kube play --replace pod.yaml
podman kube down pod.yaml
podman ps --pod --filter pod=POD
```
