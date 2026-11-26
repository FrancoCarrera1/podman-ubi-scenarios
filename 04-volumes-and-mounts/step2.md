# Bind mounts: :Z and read-only

An agent sandbox should see **only** what it needs, and read-only wherever possible. Model
that with two bind mounts. Run a detached container `bind04` from `ubi-minimal`
(`sleep infinity`) with:

- `/root/labs/04/config` mounted at `/config`, **read-only**, with SELinux relabel `Z`
- `/root/labs/04/out` mounted at `/out`, read-write, with SELinux relabel `Z`

Then, from inside the container (`podman exec`):

1. Copy `/config/agent.conf` to `/out/seen.txt`. Check that it appears on the host in
   `/root/labs/04/out/`.
2. Try to create `/config/hacked`. It must fail. Save the error message to
   `/root/labs/04/ro-proof.txt` on the host.

Look at the labels with `ls -Z /root/labs/04` (on RHEL you would see `container_file_t`).

<details><summary>Hint</summary>

Options go after a second colon, comma separated: `-v /host/dir:/ctr/dir:ro,Z`.
The error goes to stderr, so redirect `2>` on the host side. The command fails on purpose,
so add `|| true` if you are scripting it.

```
podman inspect --format '{{range .Mounts}}{{.Source}} -> {{.Destination}} rw={{.RW}}{{println}}{{end}}' bind04
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name bind04 \
  -v /root/labs/04/config:/config:ro,Z \
  -v /root/labs/04/out:/out:Z \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec bind04 cp /config/agent.conf /out/seen.txt
ls -l /root/labs/04/out/
podman exec bind04 touch /config/hacked 2> /root/labs/04/ro-proof.txt || true
cat /root/labs/04/ro-proof.txt
ls -Z /root/labs/04
```

</details>
