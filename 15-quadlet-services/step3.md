# Kill it and watch systemd bring it back

`Restart=always` is your crash recovery. Prove it works.

As **student**:

1. Note the container ID with `podman ps`.
2. Kill the container behind systemd's back: `podman kill lab15-web`.
3. Within a few seconds systemd notices, cleans up and starts a **new** container. Check
   `podman ps` (new ID), `systemctl --user status lab15-web` and the restart counter
   `systemctl --user show lab15-web -p NRestarts`. Read the story in
   `journalctl --user -u lab15-web`.

Finally `exit` the student shell: thanks to linger the service keeps serving. From root,
check it with `curl localhost:9580`, or ask student's manager directly:

```
machinectl shell student@ /usr/bin/systemctl --user status lab15-web --no-pager
```{{exec}}

A manual `systemctl --user restart` does **not** count: only automatic restarts raise
`NRestarts`.

<details><summary>Hint</summary>

```
podman kill lab15-web; sleep 3; podman ps
```

`systemctl --user stop lab15-web` is the right way to stop it on purpose: `podman stop`
alone would just get it restarted.

</details>

<details><summary>Solution</summary>

```bash
runuser -l student <<'AS_STUDENT'
set -e
podman ps --format '{{.ID}} {{.Names}} {{.Status}}'
podman kill lab15-web
sleep 3
for _ in $(seq 1 30); do
  [ "$(systemctl --user is-active lab15-web.service)" = active ] && curl -fsS http://localhost:9580/ && break
  sleep 1
done
systemctl --user show lab15-web.service -p NRestarts
podman ps --format '{{.ID}} {{.Names}} {{.Status}}'
journalctl --user -u lab15-web.service -n 5 --no-pager || true
AS_STUDENT
loginctl show-user student -p Linger
curl -fsS http://localhost:9580/
```

</details>
