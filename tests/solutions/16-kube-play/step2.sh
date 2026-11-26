#!/bin/bash
set -euo pipefail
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
