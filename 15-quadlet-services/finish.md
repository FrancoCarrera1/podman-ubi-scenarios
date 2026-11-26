# Done: Quadlet Services

You can now:

- Keep a rootless user's services running without a login (`loginctl enable-linger`)
- Describe a container and its network as Quadlet units in `~/.config/containers/systemd/`
- Debug unit generation with `quadlet -dryrun -user` before `daemon-reload`
- Rely on systemd for restarts, status and logs (`systemctl --user`, `journalctl --user`)

**Why it matters for the agent sandbox:** the agent is one long-lived container, and
Quadlet makes it a first-class systemd service on a Linux host: starts at boot, restarts
on crash, logs to the journal, no root needed. The catch for the team is that Quadlet
needs systemd on the host. On a Mac, Podman runs inside the `podman machine` VM, so every
developer would manage unit files inside that VM. That is why the next scenario looks at
`podman kube play`: one YAML file in the repo and one command, from the Mac or Linux.
You can still have both: a `NAME.kube` Quadlet unit runs that same YAML under systemd.

```bash
loginctl enable-linger student
machinectl shell student@
$(readlink -f /usr/lib/systemd/user-generators/podman-user-generator) -dryrun -user
systemctl --user daemon-reload && systemctl --user start NAME.service
systemctl --user show NAME.service -p NRestarts
journalctl --user -u NAME.service
machinectl shell student@ /usr/bin/systemctl --user status NAME.service   # from root
```
