# Rootless Podman and User Namespaces

Up to now every container ran as **root on the host**. Podman can do the same work as an
ordinary user: no daemon, no root, no `sudo`. That is *rootless* Podman, and it is the
foundation of the team's AI-agent sandbox: if the agent ever breaks out of its container,
it lands as an unprivileged user, not as root.

It works through a **user namespace**. Inside the container you see UID 0, but the kernel
maps every container UID onto a host UID the user is allowed to use:

| Container UID | Host UID | Where the range comes from |
|---------------|----------|-----------------------------|
| `0` (root) | your own UID, e.g. `1001` (`student`) | you |
| `1` .. `65536` | e.g. `100000` .. `165535` | `/etc/subuid` (`student:100000:65536`) |

```
  container (user namespace)            host
  ─────────────────────────            ──────────────────
  root      uid 0     ───────────►    student   uid 1001
  apache    uid 1001  ───────────►    (no name) uid 101000
```

Each rootless user also has a **separate image and container store** in
`~/.local/share/containers`, so `podman ps` as root and as `student` show different things.

## Become the student user

The setup created the user `student` (with `/etc/subuid` + `/etc/subgid` ranges) and
enabled *linger*, so student's systemd user manager is running. Open a real login
session as student:

```
machinectl shell student@
```{{exec}}

`machinectl shell` (package `systemd-container`) gives you a proper session with
`XDG_RUNTIME_DIR` and a user D-Bus, which rootless Podman and `systemctl --user` need.
A plain `su - student` often lacks both. Type `exit` to get back to root.

Student's lab directory is `~/labs/14` (root can reach it as `/root/labs/14/student-lab`).
The Solution blocks are written for the **root** prompt: they feed the commands to
`runuser -l student`. If you are already in the student shell, paste only the inner lines.
