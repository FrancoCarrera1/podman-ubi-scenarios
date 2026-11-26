# Reach a container by name on a user-defined network

1. Create a network **`s13-appnet`**.
2. Run **`s13-backend`** from `registry.access.redhat.com/ubi10/httpd-24` (listens on 8080),
   detached, on `s13-appnet`, serving `/root/labs/13/www` as `/var/www/html`.
   Do **not** publish a host port: only containers on the network should reach it.
3. From a throwaway `ubi-minimal` container on the same network, `curl http://s13-backend:8080/`
   and save the answer to `/root/labs/13/dns.txt`.
4. Try the same from a container on the **default** network. Name resolution fails there.

<details><summary>Hint</summary>

```
podman network inspect s13-appnet --format '{{.DNSEnabled}} {{.Subnets}}'
```{{exec}}

httpd needs a second to start: `curl --retry 10 --retry-connrefused --retry-delay 1` waits
for it. Mount read-only with `:ro,Z`.

</details>

<details><summary>Solution</summary>

```bash
podman network create s13-appnet
podman run -d --name s13-backend --network s13-appnet \
  -v /root/labs/13/www:/var/www/html:ro,Z registry.access.redhat.com/ubi10/httpd-24
podman run --rm --network s13-appnet registry.access.redhat.com/ubi10/ubi-minimal \
  curl -s --retry 10 --retry-connrefused --retry-delay 1 http://s13-backend:8080/ > /root/labs/13/dns.txt
cat /root/labs/13/dns.txt
podman run --rm registry.access.redhat.com/ubi10/ubi-minimal \
  curl -sS -m 5 http://s13-backend:8080/ || echo "no DNS on the default network"
```

</details>
