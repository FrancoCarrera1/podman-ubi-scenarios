# Let student's services outlive the login

A user's systemd manager (`user@UID.service`) normally starts at login and **stops at
logout**, taking every `systemctl --user` service with it. That is not acceptable for an
agent that must run all day. *Lingering* keeps the user manager running without a login
session, and starts it at boot.

As **root**:

1. Check student's linger state with `loginctl show-user student` (or `loginctl list-users`).
2. Enable linger for `student`.
3. Confirm that `user@UID.service` is running and that `/run/user/UID` (the
   `XDG_RUNTIME_DIR`, with the user D-Bus socket `bus`) now exists.

Then open the student shell for the next steps:

```
machinectl shell student@
```{{exec}}

<details><summary>Hint</summary>

```
loginctl enable-linger student
```{{exec}}

Linger is stored as a file in `/var/lib/systemd/linger/`. Try `ls` there.

</details>

<details><summary>Solution</summary>

```bash
loginctl enable-linger student
loginctl show-user student -p Linger
U=$(id -u student)
for _ in $(seq 1 30); do [ -S "/run/user/$U/bus" ] && break; sleep 1; done
systemctl is-active "user@$U.service"
ls -l "/run/user/$U"
```

</details>
