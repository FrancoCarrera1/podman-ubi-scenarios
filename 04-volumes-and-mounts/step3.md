# Back up and restore a volume

A volume is just data, so treat it like data: back it up. `podman volume export` writes a
volume's content as a tar archive and `podman volume import` loads a tar into a volume.

1. Export `notes04` to `/root/labs/04/notes04.tar` and list the archive with `tar -tvf`.
2. Create a new volume `notes04-restore` and import the archive into it.
3. Prove the restore worked: run a throwaway (`--rm`) `ubi-minimal` container that mounts
   `notes04-restore` **read-only** and prints `/data/notes.txt`.

<details><summary>Hint</summary>

```
podman volume export --help
podman volume import --help
```{{exec}}

Export takes `--output FILE` (or `-o`). Import needs an existing volume and a tar file.

</details>

<details><summary>Solution</summary>

```bash
podman volume export notes04 --output /root/labs/04/notes04.tar
tar -tvf /root/labs/04/notes04.tar
podman volume create notes04-restore
podman volume import notes04-restore /root/labs/04/notes04.tar
podman run --rm -v notes04-restore:/data:ro,Z registry.access.redhat.com/ubi10/ubi-minimal cat /data/notes.txt
```

</details>
