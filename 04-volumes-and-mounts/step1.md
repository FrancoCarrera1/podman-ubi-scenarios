# Data that survives the container

1. Create a named volume `notes04` and look at it with `podman volume inspect notes04`
   (note the `Mountpoint` on the host).
2. Run a detached container `app04` from `registry.access.redhat.com/ubi10/ubi-minimal`
   with the volume mounted at `/data` and the command `sleep infinity`.
3. With `podman exec`, write the line `written by the first app04` to `/data/notes.txt`.
4. **Replace** the container: remove `app04` and run a new `app04` exactly like before.
5. Show that `/data/notes.txt` is still there in the new container.

<details><summary>Hint</summary>

`-v notes04:/data` mounts a named volume. If the volume does not exist yet, `podman run`
creates it for you, but creating it explicitly is clearer.

```
podman volume ls
podman inspect --format '{{range .Mounts}}{{.Name}} -> {{.Destination}}{{end}}' app04
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman volume create notes04
podman volume inspect notes04
podman run -d --name app04 -v notes04:/data registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec app04 sh -c 'echo "written by the first app04" > /data/notes.txt'
podman rm -f app04
podman run -d --name app04 -v notes04:/data registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec app04 cat /data/notes.txt
```

</details>
