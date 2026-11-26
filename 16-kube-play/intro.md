# Kube YAML with `podman kube play`

The agent sandbox has to run the same way on every developer's machine. On Macs, Podman
runs inside a Linux VM (`podman machine`), so systemd unit files (Quadlet, scenario 15)
live *inside* that VM. The alternative the team is weighing: **one Kubernetes-style YAML
file checked into the repo, and one command** that works the same on a Mac and on Linux:

```
podman kube play agent.yaml          # create pod + containers (+ ConfigMaps, volumes)
podman kube play --replace agent.yaml   # apply changes: tear down, recreate
podman kube down agent.yaml          # stop and remove the pod (volumes stay)
```

Podman reads a useful subset of Kubernetes, with no cluster involved:

| YAML kind | What Podman creates |
|-----------|---------------------|
| `Pod` (also `Deployment`, 1 replica) | a pod with an infra container plus one container per entry |
| `ConfigMap` | nothing by itself: feeds `env` (`configMapKeyRef`) and `configMap` volumes |
| `PersistentVolumeClaim` | a named Podman volume that outlives `kube down` |
| `hostPath` volume | a bind mount from the host |

Containers created by `kube play` are named `<pod>-<container>`. And you don't have to
write the YAML from scratch: `podman kube generate` writes it from a running pod.

Your working directory is `/root/labs/16`. All commands run as root. Ports: `9680` and `9690`.
