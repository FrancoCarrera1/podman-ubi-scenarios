# Lock an agent into an internal network

1. Create an **internal** network **`s13-sandbox`**.
2. Run the "agent", a long-running `ubi-minimal` container named **`s13-agent`**
   (`sleep infinity`), attached **only** to `s13-sandbox`.
3. Attach the existing `s13-backend` to `s13-sandbox` **as well** (it becomes dual-homed:
   one leg in each network) without restarting it.
4. Prove the boundary from inside `s13-agent`:
   - `curl http://s13-backend:8080/` **works** (same network, DNS still works)
   - `curl https://registry.access.redhat.com/` **fails**
   - `curl http://1.1.1.1/` **fails** too, so it's not just DNS: there is no route out

<details><summary>Hint</summary>

`podman network connect NETWORK CONTAINER` adds a leg to a running container. Use `-m 5`
so curl gives up quickly.

```
podman inspect s13-backend --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{$v.IPAddress}}{{"\n"}}{{end}}'
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman network create --internal s13-sandbox
podman run -d --name s13-agent --network s13-sandbox \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman network connect s13-sandbox s13-backend
podman network inspect s13-sandbox --format '{{.Internal}}'
podman exec s13-agent curl -s http://s13-backend:8080/
podman exec s13-agent curl -sS -m 5 https://registry.access.redhat.com/ || echo "internet: blocked"
podman exec s13-agent curl -sS -m 5 http://1.1.1.1/ || echo "raw IP: blocked"
```

</details>
