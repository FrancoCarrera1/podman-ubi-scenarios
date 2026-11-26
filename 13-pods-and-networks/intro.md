# Pods and Networks

An AI agent sandbox is mostly a **network** problem: the agent may talk to the services you
choose and nothing else. Podman (with netavark + aardvark-dns) gives you three building blocks:

| Building block | Command | What you get |
|----------------|---------|--------------|
| User-defined network | `podman network create NET` | Its own bridge + **DNS**: containers find each other **by name** (the default `podman` network has no DNS) |
| Internal network | `podman network create --internal NET` | Same, but **no route out**: no internet, no host LAN |
| Pod | `podman pod create -p HOST:CTR NAME` | Containers share **one network namespace**: same IP, same `localhost`, ports published once on the pod |

```
        s13-appnet (DNS)                    s13-sandbox (--internal)
 ┌──────────────┐    ┌─────────────┐          ┌─────────────┐
 │ client       │───▶│ s13-backend │◀─────────│ s13-agent   │──╳──▶ internet
 │ curl by name │    │ httpd :8080 │          └─────────────┘
 └──────────────┘    └─────────────┘
                     on both networks (dual-homed)

 pod s13-web (-p 9300:8080)
 ┌──────────────────────────────────────────────────────────┐
 │ s13-web-httpd :8080 ◀── localhost ── s13-web-sidecar     │
 └──────────────────────────────────────────────────────────┘
```

The pattern you build in step 2, where the agent lives on an internal network and only one
**dual-homed** service touches both sides, is exactly how scenario 18 adds an egress
allow-list proxy.

| In this lab | Harbor connection |
|-------------|-------------------|
| Services find each other by name on one network | Harbor itself is ~8 containers (core, registry, portal, jobservice, db, redis, trivy, nginx) on a user-defined network, calling each other by name |
| Only the pod port 9300 is published | Only Harbor's `nginx` publishes 443; the database and Redis are never exposed |
| Internal network, no internet | Sandboxes pull images **only** from Harbor (a **proxy-cache project** fronts upstream registries), never from the internet directly |

Want to see a real Harbor deployment? <https://demo.goharbor.io> is a free public instance.

Your working directory is `/root/labs/13`. Setup created `www/index.html` and pulled
`ubi10/httpd-24` and `ubi10/ubi-minimal` (which has `curl`).
