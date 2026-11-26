# Ports, Env and Inspect

A container has its own network namespace and its own environment. To be useful it needs
a way **in** (a published port), a way to be **configured** without rebuilding the image
(environment variables), and you need a way to **see** what you actually started
(`podman inspect`).

```
 host                                   container web03 (netns, IP 10.88.x.y)
 ┌──────────────────────────┐           ┌───────────────────────────────┐
 │ curl localhost:8300 ─────┼─ -p 8300:8080 ─► httpd listening on :8080 │
 └──────────────────────────┘           │ runs as UID 1001 (not root)   │
                                        └───────────────────────────────┘
```

| Need | Flag / command |
|------|----------------|
| Publish a port | `-p HOSTPORT:CONTAINERPORT` (add `127.0.0.1:` in front to bind loopback only) |
| Show the mappings | `podman port NAME` |
| One env var | `-e KEY=value` |
| Many env vars | `--env-file FILE` (`KEY=value` lines, no quotes, no `export`) |
| Read any field | `podman inspect --format '{{.Some.Field}}' NAME` |

The Red Hat `ubi10/httpd-24` image listens on **8080**, not 80: it runs as an unprivileged
user, and only root may bind ports below 1024 inside the container. The host side can be
any free port. In this scenario you use **8300-8399**.

Your working directory is `/root/labs/03`.
