# Done: Private Registry with TLS and Auth

You can now:

- Build a small PKI with `openssl` (CA + server cert with a `subjectAltName`)
- Run `registry:2` with TLS and bcrypt htpasswd auth
- Trust a registry's CA **per registry** in `/etc/containers/certs.d/HOST:PORT/ca.crt`
- Log in non-interactively (`--password-stdin`) and know where `auth.json` lives
- Push, pull and inspect with credentials, from Podman and Skopeo

## Why it matters for Harbor

| You did | In Harbor you will |
|---------|--------------------|
| `localhost:9000/team/agent-base:1.0` | Push to `harbor.example.com/<project>/agent-base:1.0`; the **project** sets members, quotas, vulnerability and signature policies |
| `robot-ci` in htpasswd | Create a **robot account** per pipeline (`robot$team+ci`), scoped to push/pull on one project, with an expiry. Never use a human's login in CI |
| `certs.d/localhost:9000/ca.crt` | Drop Harbor's CA into `/etc/containers/certs.d/harbor.example.com/ca.crt` on every build host and node. Fix trust, never `--tls-verify=false` |
| `--password-stdin` | Pipe the robot secret from your CI secret store: `echo "$HARBOR_ROBOT_SECRET" \| podman login --username 'robot$team+ci' --password-stdin harbor.example.com` (single quotes: `$` in robot names!) |
| `skopeo inspect --creds` | Same against Harbor; the UI also shows the digest, **Trivy** scan results and signatures for that artifact |

Try the exact same flow on the public demo at <https://demo.goharbor.io>.

## Cheat-sheet

```bash
openssl req -x509 -newkey rsa:4096 -nodes -keyout ca.key -out ca.crt -subj "/CN=My CA" \
  -addext basicConstraints=critical,CA:TRUE
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out server.crt \
  -extfile <(printf "subjectAltName=DNS:registry.example.com")
podman run --rm --entrypoint htpasswd registry.access.redhat.com/ubi10/httpd-24 -Bbn USER PASS
mkdir -p /etc/containers/certs.d/HOST:PORT && cp ca.crt /etc/containers/certs.d/HOST:PORT/
podman login --username USER --password-stdin HOST:PORT < secretfile
podman login --get-login HOST:PORT        # who am I logged in as?
podman logout HOST:PORT
skopeo inspect --no-tags --creds USER:PASS docker://HOST:PORT/project/repo:tag
```
