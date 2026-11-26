# Private Registry with TLS and Auth

You are about to stand up **Harbor** for the team. Before clicking through Harbor's UI, it pays
to know what a registry really needs from the client side, because that part is identical for
Harbor, Quay, or the plain `registry:2` you run here:

1. **TLS the client trusts**: your own CA, installed where Podman looks for it.
2. **Credentials**: a username/password the client stores in an auth file.
3. **A namespace and tag**: `host:port/project/repo:tag`.

| In this lab (`registry:2`) | In Harbor |
|----------------------------|-----------|
| `localhost:9000/team/...` | **Project** `team` (repo namespace with its own members, quotas, policies) |
| htpasswd user `robot-ci` | **Robot account** `robot$team+ci` with push/pull scope, used by CI |
| Self-signed CA you create with `openssl` | Harbor's CA (or your company CA): same `/etc/containers/certs.d/` trust |
| `podman login --password-stdin` | Same command, robot token piped in from the CI secret store |
| Pull with `skopeo inspect --creds` | Same, plus Harbor shows Trivy scan results next to the digest |

```
  podman / skopeo                          registry:2 (Harbor stand-in)
 ┌────────────────────────────┐  HTTPS   ┌─────────────────────────────┐
 │ /etc/containers/certs.d/   │  :9000   │ server.crt (SAN localhost)  │
 │   localhost:9000/ca.crt    │ ───────▶ │ server.key                  │
 │ auth.json (robot-ci)       │ ◀─────── │ htpasswd (bcrypt)           │
 └────────────────────────────┘          └─────────────────────────────┘
   TLS handshake checks the CA, the registry answers 401, the client retries with Basic auth
```

The one thing you will **not** do is `--tls-verify=false`: that habit is how a lab shortcut
ends up in a production pipeline. Scenario 11 shows when an insecure registry is acceptable
and how to scope it.

Want to try the same client commands against a real Harbor? <https://demo.goharbor.io> is a
free public demo (create a user, then a project, and push to `demo.goharbor.io/<project>/...`).
It is wiped regularly, so never put anything there you care about.

Your working directory is `/root/labs/10`. Setup pre-created `certs/`, `auth/`,
`image/Containerfile`, and the robot's password in `robot-ci.password`.
