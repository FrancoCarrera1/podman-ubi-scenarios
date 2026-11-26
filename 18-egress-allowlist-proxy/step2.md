# Wire two networks and start the proxy

1. Create two networks:
   - **`sandbox-internal`**, marked *internal*: containers on it can talk to each other,
     but there is no gateway to the outside world.
   - **`sandbox-egress`**, an ordinary bridge with internet access.
2. Run **`egress-proxy`** from your image, attached to **both** networks. Harden the
   doorman too: read-only root, no capabilities, no new privileges.
3. Bind-mount the host **directory** `/root/labs/18/proxy/allowlist` read-only over
   `/etc/squid/allowlist`, so you can edit the guest list later without rebuilding the image.
4. Test the doorman from inside itself with `curl -x http://127.0.0.1:3128`:
   `https://registry.access.redhat.com/v2/` gets a real HTTP status, and
   `https://example.com/` gets a 403 to its `CONNECT`.

<details><summary>Hint</summary>

`podman network create --internal NAME`. Give `podman run` the `--network` flag twice
to attach a container to two networks.

Why mount the **directory** and not `domains.txt` alone? A single-file bind mount
pins the file's *inode*. Editors and `sed -i` write a new file and rename it over the
old one, so the container would keep seeing the old version. A directory mount always
shows the current file. On SELinux hosts, `:Z` relabels the directory for the container.

`curl -w '%{http_connect}'` prints the proxy's answer to `CONNECT`, and
`%{http_code}` prints the final server's.

```
podman logs egress-proxy
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman network create --internal sandbox-internal
podman network create sandbox-egress

podman run -d --name egress-proxy \
  --network sandbox-egress \
  --network sandbox-internal \
  --read-only --cap-drop=ALL --security-opt no-new-privileges \
  -v /root/labs/18/proxy/allowlist:/etc/squid/allowlist:ro,Z \
  localhost/egress-proxy:1.0

sleep 3
podman exec egress-proxy curl -sS -o /dev/null -w 'redhat.com via proxy: HTTP %{http_code}\n' \
  -x http://127.0.0.1:3128 https://registry.access.redhat.com/v2/
podman exec egress-proxy curl -sS -o /dev/null -w 'example.com via proxy: CONNECT %{http_connect}\n' \
  -x http://127.0.0.1:3128 https://example.com/ || true
podman logs --tail 2 egress-proxy
```

</details>
