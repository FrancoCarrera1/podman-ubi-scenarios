# Write a `.container` and a `.network` unit

As **student**, in `~/.config/containers/systemd/`:

1. Create `lab15.network`: a `[Network]` section is enough (a `Label=` is a nice touch).
2. Create `lab15-web.container` that:
   - runs `registry.access.redhat.com/ubi10/python-312-minimal:latest` as container `lab15-web`, with
     `Exec=python3 -m http.server 8080 --directory /var/www/html` (a tiny static web server)
   - joins the network from `lab15.network` (`Network=lab15.network`)
   - publishes host port `9580` to the container's `8080`
   - mounts `%h/labs/15/html` at `/var/www/html` (with `:Z`; `%h` is your home)
   - has `Restart=always` in `[Service]` and `WantedBy=default.target` in `[Install]`
3. **Before** reloading, ask the Quadlet generator what it would produce. It is not on the
   `PATH`, so find it: it is linked from `/usr/lib/systemd/user-generators/`. Run it with
   `-dryrun -user`. Syntax errors show up here instead of as a silently missing service.
4. `systemctl --user daemon-reload`, then start `lab15-web.service` and
   `curl http://localhost:9580/`.

There is no `systemctl --user enable`: generated units are enabled by their `[Install]`
section at every `daemon-reload`.

<details><summary>Hint</summary>

```
ls -l /usr/lib/systemd/user-generators/
```{{exec}}

A `.container` file has the sections `[Unit]`, `[Container]` (keys like `Image=`,
`ContainerName=`, `PublishPort=`, `Network=`, `Volume=`), `[Service]` and `[Install]`.
`man podman-systemd.unit` lists them all. If the service is missing after a reload, the
dry run (or `journalctl --user -b | grep -i quadlet`) tells you why.

</details>

<details><summary>Solution</summary>

```bash
runuser -l student <<'AS_STUDENT'
set -e
cat > ~/.config/containers/systemd/lab15.network <<'UNIT'
[Network]
Label=course=podman-ubi
UNIT
cat > ~/.config/containers/systemd/lab15-web.container <<'UNIT'
[Unit]
Description=Lab 15 web server (rootless Quadlet)

[Container]
ContainerName=lab15-web
Image=registry.access.redhat.com/ubi10/python-312-minimal:latest
Exec=python3 -m http.server 8080 --directory /var/www/html
Network=lab15.network
PublishPort=9580:8080
Volume=%h/labs/15/html:/var/www/html:Z

[Service]
Restart=always

[Install]
WantedBy=default.target
UNIT
QUADLET=$(readlink -f /usr/lib/systemd/user-generators/podman-user-generator)
echo "quadlet is $QUADLET"
"$QUADLET" -dryrun -user
systemctl --user daemon-reload
systemctl --user start lab15-web.service
systemctl --user is-active lab15-web.service
for _ in $(seq 1 30); do curl -fsS http://localhost:9580/ && break; sleep 1; done
curl -fsS http://localhost:9580/
AS_STUDENT
```

</details>
