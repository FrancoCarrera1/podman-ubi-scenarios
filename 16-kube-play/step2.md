# Add a ConfigMap and a persistent volume

Generated YAML is a starting point. Now write the version you'd check into a repo.

1. Remove the running pod with `podman kube down /root/labs/16/lab16-web.yaml`.
2. Write `/root/labs/16/web.yaml` with three documents separated by `---`:
   - a **ConfigMap** `lab16-config` with the keys `GREETING: Hello from a ConfigMap` and
     `index.html` (any HTML containing `page from a ConfigMap`)
   - a **PersistentVolumeClaim** `lab16-data`
   - a **Pod** `lab16-web` with one container `httpd` (`ubi10/httpd-24`, `8080` → host `9680`)
     that gets `GREETING` from the ConfigMap as an env var, mounts the ConfigMap's
     `index.html` into `/var/www/html`, and mounts the claim at `/data`
3. Play it, check the env var and `curl localhost:9680`.
4. Write a file `/data/survived.txt` inside the container (as root: `podman exec -u 0`,
   because `/data` belongs to root and httpd runs as UID 1001).
5. `kube down` the YAML, check `podman volume ls`, play it again: `survived.txt` is still there.

<details><summary>Hint</summary>

```
env:
- name: GREETING
  valueFrom:
    configMapKeyRef: {name: lab16-config, key: GREETING}
```

Volumes are declared once under `spec.volumes` (`configMap:` / `persistentVolumeClaim:`)
and mounted per container under `volumeMounts`. If a play fails half way, look at
`podman pod ps`: a leftover pod blocks the next play until you `kube down` it or use
`--replace`.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/16
podman kube down lab16-web.yaml
cat > web.yaml <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: lab16-config
data:
  GREETING: Hello from a ConfigMap
  index.html: |
    <h1>Lab 16: page from a ConfigMap</h1>
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: lab16-data
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 100Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: lab16-web
spec:
  containers:
  - name: httpd
    image: registry.access.redhat.com/ubi10/httpd-24:latest
    ports:
    - containerPort: 8080
      hostPort: 9680
    env:
    - name: GREETING
      valueFrom:
        configMapKeyRef:
          name: lab16-config
          key: GREETING
    volumeMounts:
    - name: html
      mountPath: /var/www/html
    - name: data
      mountPath: /data
  volumes:
  - name: html
    configMap:
      name: lab16-config
      items:
      - key: index.html
        path: index.html
  - name: data
    persistentVolumeClaim:
      claimName: lab16-data
YAML
podman kube play web.yaml
podman exec lab16-web-httpd printenv GREETING
podman exec -u 0 lab16-web-httpd sh -c 'date > /data/survived.txt'
podman kube down web.yaml
podman volume ls --filter name=lab16
podman kube play web.yaml
podman exec lab16-web-httpd cat /data/survived.txt
for _ in $(seq 1 20); do curl -fsS http://localhost:9680/ && break; sleep 1; done
```

</details>
