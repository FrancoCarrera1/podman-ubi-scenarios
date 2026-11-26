# Publish UBI httpd on a host port

1. Run `registry.access.redhat.com/ubi10/httpd-24` detached, named `web03`, publishing
   host port **8300** to the container's port **8080**.
2. Copy `/root/labs/03/index.html` into the container's document root `/var/www/html/`
   (you learned `podman cp` in scenario 02).
3. Fetch the page from the host with `curl http://localhost:8300/`.

Look at `podman ps`: the `PORTS` column shows `0.0.0.0:8300->8080/tcp`.

<details><summary>Hint</summary>

`-p 8300:8080` is *host:container*. httpd needs a second or two to start; if `curl` says
"connection refused", wait and retry. `podman logs web03` shows Apache's startup.

```
curl -s http://localhost:8300/
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name web03 -p 8300:8080 registry.access.redhat.com/ubi10/httpd-24
podman cp /root/labs/03/index.html web03:/var/www/html/index.html
for i in $(seq 30); do curl -sf http://localhost:8300/ && break; sleep 1; done
podman ps --filter name=web03 --format '{{.Names}}  {{.Ports}}'
```

</details>
