# Fix a broken multi-container YAML

A colleague committed `/root/labs/16/agent-stack.yaml`: a pod `lab16-agent` with a
`web` container and a `probe` sidecar that curls the web container every 5 seconds
(containers in a pod share `localhost`). It is supposed to answer on host port `9690`.

It has **two bugs**. Find and fix them in the file, then play it until:

- `lab16-agent-web` and `lab16-agent-probe` are both running
- `podman logs lab16-agent-probe` shows HTTP codes from Apache (`403` is fine, `000` is not)
- `curl -s -o /dev/null -w '%{http_code}\n' localhost:9690` gets an answer

Use `podman kube play --replace` to apply each fix: it tears down the previous attempt
(even a half-created one) and creates everything again.

<details><summary>Hint</summary>

Bug 1 shows up as soon as you play it: read the pull error carefully, letter by letter.

Bug 2 is quieter: the probe gets answers on `localhost:8080`, but the host port does not.
`hostPort` forwards to `containerPort`. Which port does `httpd-24` listen on?

```
podman kube play --replace /root/labs/16/agent-stack.yaml
```

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/16
podman kube play agent-stack.yaml || echo "play failed: read the error above"
sed -i -e 's#ubi10/ubi-minmal#ubi10/ubi-minimal#' -e 's#containerPort: 80$#containerPort: 8080#' agent-stack.yaml
podman kube play --replace agent-stack.yaml
for _ in $(seq 1 30); do podman logs lab16-agent-probe 2>/dev/null | grep -Eqx '200|403' && break; sleep 1; done
podman logs lab16-agent-probe
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9690/
```

</details>
