# From a running pod to YAML and back

1. Imperatively create a pod `lab16-web` that publishes host port `9680` to port `8080`,
   and run a container `lab16-httpd` from `registry.access.redhat.com/ubi10/httpd-24:latest`
   inside it.
2. Export the pod with `podman kube generate` to `/root/labs/16/lab16-web.yaml` and read it.
   Notice the `hostPort`, the image and the `securityContext` Podman filled in.
3. Delete the pod completely.
4. Recreate it from the YAML with `podman kube play`. List the containers: the httpd one
   is now called `lab16-web-lab16-httpd`.

`curl -s -o /dev/null -w '%{http_code}\n' localhost:9680` returns **403**: Apache's welcome
page, because there is no `index.html` yet. Any HTTP answer proves the port works.

<details><summary>Hint</summary>

```
podman pod create --name lab16-web -p 9680:8080
podman kube generate --help
```

Ports are published on the **pod** (its infra container), not on the containers inside it.
`podman pod rm -f` removes a pod and all its containers.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/16
podman pod create --name lab16-web -p 9680:8080
podman run -d --pod lab16-web --name lab16-httpd registry.access.redhat.com/ubi10/httpd-24:latest
podman ps --pod --filter pod=lab16-web
podman kube generate lab16-web -f lab16-web.yaml
cat lab16-web.yaml
podman pod rm -f lab16-web
podman kube play lab16-web.yaml
podman ps --pod --filter pod=lab16-web
for _ in $(seq 1 20); do curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9680/ | grep -Eq '200|403' && break; sleep 1; done
```

</details>
