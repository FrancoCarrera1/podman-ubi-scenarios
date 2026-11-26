# Read the user namespace map

`podman unshare` runs a command inside student's user namespace *without* a container.
It is the tool for looking at (and fixing) files owned by sub-UIDs.

As **student**:

1. Print the namespace's UID map with `podman unshare cat /proc/self/uid_map` and save
   the output to `~/labs/14/uid_map.txt`. Each line reads
   `<first container UID> <first host UID> <count>`. Compare it with `/etc/subuid`.
2. Work out which **host** UID a process running as UID `1001` *inside* a container gets
   (UID 1001 is the default user of Red Hat's runtime images, e.g. `httpd-24`).
   Write the number to `~/labs/14/uid1001.txt`.
3. Prove it: run a container with `--user 1001` and check it with `podman top ... huser`.

<details><summary>Hint</summary>

Line 2 of the map is `1 <start> 65536`: container UID 1 is host UID `<start>`, so
container UID `N` is host UID `<start> + N - 1`.

```
podman unshare cat /proc/self/uid_map
```

Also try `podman unshare id` and `podman unshare ls -ln ~/.local/share/containers/storage`.

</details>

<details><summary>Solution</summary>

```bash
runuser -l student <<'AS_STUDENT'
set -e
grep student /etc/subuid
podman unshare cat /proc/self/uid_map | tee ~/labs/14/uid_map.txt
podman run -d --name lab14-u1001 --user 1001 registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman top lab14-u1001 user huser
podman top lab14-u1001 huser | tail -n 1 > ~/labs/14/uid1001.txt
podman rm -f -t 0 lab14-u1001
cat ~/labs/14/uid1001.txt
AS_STUDENT
```

</details>
