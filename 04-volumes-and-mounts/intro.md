# Volumes and Mounts

In scenario 02 you saw that `podman rm` throws away everything a container wrote. Anything
that must outlive the container goes **outside** it, mounted in:

```
 host                                         container
 /var/lib/containers/storage/volumes/notes04 ──► /data        named volume (Podman manages it)
 /root/labs/04/config  ── :ro,Z ─────────────► /config      bind mount, read-only
 /root/labs/04/out     ── :Z ────────────────► /out         bind mount, read-write
```

| | Named volume `-v NAME:/path` | Bind mount `-v /host/dir:/path` |
|---|---|---|
| Who creates the directory | Podman (`podman volume create`, or on first use) | you |
| Where it lives | Podman's storage | anywhere on the host |
| Backup / move | `podman volume export` / `import` | your usual tools |
| Typical use | databases, caches, app state | config files, source code, build output |

Mount options you append after a second colon (comma separated):

| Option | Meaning |
|--------|---------|
| `ro` | read-only inside the container: writes fail with *Read-only file system* |
| `Z` | SELinux: relabel the content *private* to this container (`container_file_t` + unique MCS label) |
| `z` | SELinux: relabel it *shared* between containers |

**About `:Z` on this VM:** Killercoda runs Ubuntu, which uses AppArmor, not SELinux, so
`:Z` is accepted and does nothing here. On RHEL/Fedora (SELinux enforcing) a bind mount
*without* `:Z`/`:z` gives you `Permission denied` inside the container, even as root. Write
it every time, so the same command works on your RHEL hosts.

Your working directory is `/root/labs/04`.
