# Run the registry, trust its CA and log in

1. Run `docker.io/library/registry:2` as a detached container named **`s10-registry`**,
   publishing host port **9000** to the registry's port 5000, with:
   - TLS: `REGISTRY_HTTP_TLS_CERTIFICATE` and `REGISTRY_HTTP_TLS_KEY` pointing at your
     mounted `server.crt` / `server.key`
   - Basic auth: `REGISTRY_AUTH=htpasswd`, `REGISTRY_AUTH_HTPASSWD_REALM`,
     `REGISTRY_AUTH_HTPASSWD_PATH` pointing at your mounted `htpasswd`
2. Make Podman/Skopeo **trust your CA for this registry only** by copying `ca.crt` to
   `/etc/containers/certs.d/localhost:9000/ca.crt`. (The directory name is `host:port`.)
3. Log in as `robot-ci` with `--password-stdin`, so the password never appears in
   `ps` output or shell history.
4. Find the auth file Podman wrote and look inside it. For root it's
   `/run/containers/0/auth.json`, or `$XDG_RUNTIME_DIR/containers/auth.json` when that
   variable is set. It's on a tmpfs, so a reboot logs you out.

<details><summary>Hint</summary>

Mount the two directories read-only, e.g. `-v /root/labs/10/certs:/certs:ro,Z`.
`:Z` relabels for SELinux hosts and is ignored on Ubuntu.

Without credentials the registry must answer **401**:

```
curl -s -o /dev/null -w '%{http_code}\n' --cacert /root/labs/10/certs/ca.crt https://localhost:9000/v2/
```{{exec}}

The "secret" in auth.json is only base64 (`echo ... | base64 -d`), not encryption. Protect the file,
or on a workstation use a credential helper.

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name s10-registry -p 9000:5000 \
  -v /root/labs/10/certs:/certs:ro,Z \
  -v /root/labs/10/auth:/auth:ro,Z \
  -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/server.crt \
  -e REGISTRY_HTTP_TLS_KEY=/certs/server.key \
  -e REGISTRY_AUTH=htpasswd \
  -e REGISTRY_AUTH_HTPASSWD_REALM="Lab10 Registry" \
  -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
  docker.io/library/registry:2
mkdir -p /etc/containers/certs.d/localhost:9000
cp /root/labs/10/certs/ca.crt /etc/containers/certs.d/localhost:9000/ca.crt
curl -s -o /dev/null -w '%{http_code}\n' -m 2 --retry 15 --retry-all-errors --retry-delay 1 \
  --cacert /root/labs/10/certs/ca.crt https://localhost:9000/v2/
podman login --username robot-ci --password-stdin localhost:9000 < /root/labs/10/robot-ci.password
podman login --get-login localhost:9000
ls -l /run/containers/0/auth.json "${XDG_RUNTIME_DIR:-/nonexistent}/containers/auth.json" 2>/dev/null || true
```

</details>
