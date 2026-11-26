# Share localhost in a pod with a sidecar

Containers in a pod share one network namespace. A sidecar (log shipper, health checker,
proxy) reaches the main app on `localhost`, and the **pod** publishes ports, not the containers.

1. Create a pod **`s13-web`** that publishes host port **9300** to port 8080.
2. In it, run **`s13-web-httpd`** (`ubi10/httpd-24`, serving `/root/labs/13/www`).
3. In it, run a sidecar **`s13-web-sidecar`** (`ubi10/ubi-minimal`) that loops forever:
   `curl -s http://localhost:8080/` every 3 seconds, so its logs show what it fetched.
4. Check from the host with `curl http://localhost:9300/`, and look at the sidecar's logs.

<details><summary>Hint</summary>

`podman run --pod s13-web ...` puts a container in the pod. Don't add `-p` to the containers:
ports belong to the pod (its *infra* container holds the namespace).

```
podman pod ps; podman ps --pod --filter pod=s13-web
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman pod create --name s13-web -p 9300:8080
podman run -d --pod s13-web --name s13-web-httpd \
  -v /root/labs/13/www:/var/www/html:ro,Z registry.access.redhat.com/ubi10/httpd-24
podman run -d --pod s13-web --name s13-web-sidecar registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do curl -s http://localhost:8080/; sleep 3; done'
curl -s --retry 10 --retry-connrefused --retry-delay 1 http://localhost:9300/
sleep 4
podman logs --tail 3 s13-web-sidecar
podman ps --pod --filter pod=s13-web
```

</details>
