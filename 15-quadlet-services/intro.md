# Quadlet Services

The agent sandbox is **one long-lived container**. Something has to start it at boot,
restart it when it dies, and give you `status` and logs. On Linux that something is
systemd, and **Quadlet** is how Podman plugs into it: you write a short declarative unit
file, and a systemd *generator* turns it into a full `.service` on every `daemon-reload`.

```
~/.config/containers/systemd/            systemd generator             systemctl --user
  lab15.network      ──┐                (podman-user-generator          start / status
  lab15-web.container ─┴─► quadlet ───►  = quadlet)  ──►  lab15-network.service
                                                          lab15-web.service  ──► podman run ...
```

| Quadlet file | Becomes | Podman 4.9 support |
|--------------|---------|--------------------|
| `NAME.container` | `NAME.service` running `podman run` | yes |
| `NAME.network` | `NAME-network.service` creating network `systemd-NAME` | yes |
| `NAME.volume` | `NAME-volume.service` creating volume `systemd-NAME` | yes |
| `NAME.kube` | `NAME.service` running `podman kube play` | yes |
| `.pod`, `.build` | | only in Podman 5+, not used here |

Rootful units live in `/etc/containers/systemd/`. **Rootless** units (what you do here, as
`student`) live in `~/.config/containers/systemd/` and run under student's own systemd
*user manager*, controlled with `systemctl --user`.

The team is weighing this against a `podman kube play` YAML (next scenario). Quadlet is the
native Linux answer; keep it in mind when you compare the two.

## Become the student user

You will switch between two shells:

- **root** (this terminal), for `loginctl` in step 1
- **student**, opened with `machinectl shell student@` (a real login session with
  `XDG_RUNTIME_DIR` and a user D-Bus; a plain `su - student` often has neither, and then
  `systemctl --user` fails with *Failed to connect to bus*)

Student's lab directory is `~/labs/15`; its web page is `~/labs/15/html/index.html`.
Root sees both as `/root/labs/15/student-lab` and `/root/labs/15/student-quadlets`.
The Solution blocks are written for the **root** prompt (they feed commands to
`runuser -l student`). If you are already in the student shell, paste only the inner lines.
