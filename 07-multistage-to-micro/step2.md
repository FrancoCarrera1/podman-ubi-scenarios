# Compare sizes and run it non-root

1. Tag the **builder stage** as **`localhost/hello07:builder`**, so you can compare it
   with the final image. Use `podman build --target builder`. It comes from the cache almost instantly.
2. Compare the sizes of `localhost/hello07:builder` and `localhost/hello07:1.0`.
3. Run the final image detached as a container named **`hello07`**, publishing host port
   **8700** to 8080, and `curl http://localhost:8700/`. The reply shows the uid.

<details><summary>Hint</summary>

```
podman images --filter reference='localhost/hello07' --format '{{.Repository}}:{{.Tag}}  {{.Size}}'
```{{exec}}

`podman top CONTAINER user huser pid comm` shows the uid inside the container (`user`) and the
uid on the host (`huser`). With rootful podman and no user namespace they are the same: 1001,
not root.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/07
# The builder stage is cached, so tagging it is instant
podman build --target builder -t localhost/hello07:builder .
podman images --filter reference='localhost/hello07' --format '{{.Repository}}:{{.Tag}}  {{.Size}}'
podman run -d --name hello07 -p 8700:8080 localhost/hello07:1.0
sleep 1
curl -s http://localhost:8700/
podman top hello07 user huser pid comm
```

</details>
