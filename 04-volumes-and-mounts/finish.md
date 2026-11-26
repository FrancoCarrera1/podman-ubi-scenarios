# Done: Volumes and Mounts

You can now:

- Keep state in a named volume so containers can be replaced freely
- Bind-mount host directories with `:Z` (needed on SELinux hosts like RHEL, harmless elsewhere)
- Mount content read-only with `:ro` and prove that writes fail
- See what is mounted where with `inspect --format '{{range .Mounts}}...{{end}}'`
- Back up and restore a volume with `podman volume export` / `import`

**Why it matters for Harbor / agent sandboxes:** a container image (what you push to
Harbor) should be stateless and identical everywhere; state and config come in through
mounts at run time. For an AI agent sandbox, mounts *are* the security boundary for files:
mount only the directories the agent needs, make everything read-only except one scratch or
output directory, and keep `:Z` so SELinux confines each sandbox to its own files.
Scenario 17 builds on exactly this.

```bash
podman volume create notes04 && podman volume inspect notes04
podman run -d --name app04 -v notes04:/data IMAGE sleep infinity
podman run -d --name bind04 -v /host/config:/config:ro,Z -v /host/out:/out:Z IMAGE sleep infinity
podman inspect --format '{{range .Mounts}}{{.Source}} -> {{.Destination}} rw={{.RW}}{{println}}{{end}}' bind04
podman volume export notes04 --output notes04.tar
podman volume create notes04-restore && podman volume import notes04-restore notes04.tar
podman volume ls && podman volume rm notes04-restore
```
