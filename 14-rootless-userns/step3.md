# Bind mounts and `--userns=keep-id`

Setup created `~/labs/14/shared`, owned by student, mode `755`. An agent sandbox
needs exactly this: a workspace directory from the host that the agent can write to.

As **student**, mount it at `/data` (add `:Z` so SELinux hosts relabel it; on Ubuntu it is
a harmless no-op) and observe:

1. With default settings, `ls -ln /data` inside the container. Who owns the files?
2. As `--user 1001`, try to create a file in `/data`. Why is it denied?
3. Now use `--userns=keep-id`: your host UID is mapped to the **same** UID inside, and the
   container runs as you. From such a container, write the output of `id -u` to
   `/data/from-container.txt`.

The file on the host must be owned by student and contain student's UID.

<details><summary>Hint</summary>

Without keep-id, host `student` *is* container root, so files show as owned by `0`, and
container UID 1001 is a sub-UID that has no rights on a `755` student directory.

```
podman run --rm --userns=keep-id -v ~/labs/14/shared:/data:Z \
  registry.access.redhat.com/ubi10/ubi-minimal id
```

</details>

<details><summary>Solution</summary>

```bash
runuser -l student <<'AS_STUDENT'
set -e
podman run --rm -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal ls -ln /data
podman run --rm --user 1001 -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal \
  touch /data/as-1001.txt || echo "denied, as expected: UID 1001 is a subuid on the host"
podman run --rm --userns=keep-id -v ~/labs/14/shared:/data:Z registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'id; id -u > /data/from-container.txt'
ls -ln ~/labs/14/shared
AS_STUDENT
```

</details>
