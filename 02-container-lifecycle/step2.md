# Exec into it and copy files in and out

`podman exec` starts an **extra** process inside a running container (PID 1 keeps running).
`podman cp` moves files across the container boundary without needing a shell or a mount.

1. Using `podman exec`, read the container's hostname (`/etc/hostname`) and save it on the
   host as `/root/labs/02/hostname.txt`. Compare it with the container ID in `podman ps`.
2. Copy the host file `/root/labs/02/note.txt` **into** `ticker` as `/tmp/note.txt`, and
   check it arrived with `podman exec`.
3. Copy the container's `/tmp/ticks.log` **out** to `/root/labs/02/ticks.log`.
4. Bonus: open an interactive shell with `podman exec -it ticker bash`, look around
   (`ps` is not installed in ubi-minimal, try `ls /proc`), and `exit`. The container survives.

<details><summary>Hint</summary>

```
podman exec ticker cat /etc/hostname
```{{exec}}

The redirect `>` runs on the host, so `podman exec ... > file` writes a host file.
`podman cp` works in both directions: `podman cp HOSTPATH ticker:/path` and
`podman cp ticker:/path HOSTPATH`.

</details>

<details><summary>Solution</summary>

```bash
podman exec ticker cat /etc/hostname > /root/labs/02/hostname.txt
podman ps --filter name=ticker --format '{{.ID}} {{.Names}}'
podman cp /root/labs/02/note.txt ticker:/tmp/note.txt
podman exec ticker cat /tmp/note.txt
podman cp ticker:/tmp/ticks.log /root/labs/02/ticks.log
wc -l /root/labs/02/ticks.log
```

</details>
