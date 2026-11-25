# Run throwaway containers

`--rm` deletes the container as soon as it exits, so quick commands don't leave clutter.

1. Using `ubi-minimal` and `--rm`, run `cat /etc/redhat-release` and save the output to
   `/root/labs/01/release.txt`.
2. Using `ubi-micro` and `--rm`, try to find a package manager. Run
   `ls /usr/bin/dnf /usr/bin/microdnf`. It fails, and that is the point: micro has none.
3. When you are done, **no** containers (running or stopped) created from `ubi-minimal`
   may remain. Check with `podman ps -a`.

<details><summary>Hint</summary>

Redirect on the host side: `podman run --rm IMAGE COMMAND > file`.
If you forgot `--rm`, clean up with `podman rm CONTAINER`.

</details>

<details><summary>Solution</summary>

```bash
podman run --rm registry.access.redhat.com/ubi10/ubi-minimal cat /etc/redhat-release > /root/labs/01/release.txt
cat /root/labs/01/release.txt
podman run --rm registry.access.redhat.com/ubi10/ubi-micro ls /usr/bin/dnf /usr/bin/microdnf || echo "no package manager in ubi-micro"
podman ps -a
```

</details>
