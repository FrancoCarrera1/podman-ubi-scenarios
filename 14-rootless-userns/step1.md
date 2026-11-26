# Run a rootless container

As **student** (`machinectl shell student@`):

1. Run a long-lived container named `lab14-sleeper` from
   `registry.access.redhat.com/ubi10/ubi-minimal` that executes `sleep infinity`.
2. Compare the user *inside* the container with the user that owns the process on the
   **host**. `podman top` can show both: the `user` and `huser` descriptors.
3. Save the host user of the container's root process (name or UID) to
   `~/labs/14/huser.txt`.

Then `exit` to root and run `podman ps`: root does not see student's container at all.

<details><summary>Hint</summary>

```
podman top lab14-sleeper user huser pid
```

`ps -o user,pid,cmd -p PID` on the host (with the PID from
`podman inspect --format '{{.State.Pid}}' lab14-sleeper`) tells the same story from
the kernel's point of view: `root` in the container is `student` outside.

</details>

<details><summary>Solution</summary>

```bash
runuser -l student <<'AS_STUDENT'
set -e
podman run -d --name lab14-sleeper registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman top lab14-sleeper user huser pid
ps -o user,pid,cmd -p "$(podman inspect --format '{{.State.Pid}}' lab14-sleeper)"
podman top lab14-sleeper huser | tail -n 1 > ~/labs/14/huser.txt
cat ~/labs/14/huser.txt
AS_STUDENT
```

</details>
