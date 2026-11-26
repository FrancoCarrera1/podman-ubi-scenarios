# Done: Rootless Podman

You can now:

- Run containers as an unprivileged user, each with its own image store
- Read a user namespace map and translate container UIDs to host UIDs
- Inspect namespace-owned files with `podman unshare`
- Give a container write access to a host directory with `--userns=keep-id`

| Option | Container root is | Your files inside appear as | Use when |
|--------|-------------------|-----------------------------|----------|
| default rootless | you (host) | `root` | the image runs as root |
| `--userns=keep-id` | a sub-UID | you (same UID) | sharing a workspace dir with the host |

**Why it matters for the agent sandbox:** rootless is the base layer every other hardening
step builds on. If the agent escapes its container it is `student`, not root: it cannot
read other users' files, load kernel modules or touch root's containers. On a Mac,
`podman machine` runs rootless by default too, so this is the mode the team already uses.
The agent's workspace is a bind mount, and `keep-id` is how its output stays owned by you.

```bash
machinectl shell student@
podman top CONTAINER user huser
podman unshare cat /proc/self/uid_map
podman run --rm --userns=keep-id -v ~/work:/work:Z IMAGE CMD
```
