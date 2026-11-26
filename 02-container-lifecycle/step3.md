# Restart policies and clean removal

1. Play with the states: `podman stop ticker`, check `podman ps -a`, then `podman start ticker`
   and `podman restart ticker`. The ticks in `/tmp/ticks.log` survive, because it is still the
   **same** container.
2. You cannot change an existing container's restart policy in Podman 4.9, so **replace**
   `ticker`: remove it and run it again with the same name, image and command, plus
   `--restart=always`. Check `/tmp/ticks.log` in the new one. The old ticks are gone,
   because `rm` deleted the container's writable layer.
3. Run a container named `flaky` from `ubi-minimal` that always fails
   (`sh -c 'echo "flaky run at $(date +%T)"; sleep 1; exit 3'`) with
   `--restart=on-failure:3`, detached. Podman retries it 3 times, then gives up.
4. Once it has given up (`Exited (3)`), write its restart count to
   `/root/labs/02/flaky-restarts.txt` (just the number) and **remove** `flaky`.

Note: `podman stop` on an `always` container does *not* trigger a restart. After a host
reboot, restarting it is systemd's job (`podman-restart.service`, or Quadlet in scenario 15).

<details><summary>Hint</summary>

```
podman ps -a --format '{{.Names}}\t{{.Status}}'
```{{exec}}

`podman rm -f ticker` stops and removes in one go. The counter is in `podman inspect`:
`--format '{{.RestartCount}}'`, and the policy in `'{{.HostConfig.RestartPolicy.Name}}'`.
`podman logs flaky` shows one line per attempt.

</details>

<details><summary>Solution</summary>

```bash
podman stop ticker
podman ps -a --filter name=ticker --format '{{.Names}}\t{{.Status}}'
podman start ticker
podman restart ticker
podman exec ticker wc -l /tmp/ticks.log
podman rm -f ticker
podman run -d --name ticker --restart=always registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do echo "tick $(date +%T)" | tee -a /tmp/ticks.log; sleep 2; done'
podman exec ticker wc -l /tmp/ticks.log
podman run -d --name flaky --restart=on-failure:3 registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'echo "flaky run at $(date +%T)"; sleep 1; exit 3'
for i in $(seq 60); do
  [ "$(podman inspect --format '{{.State.Status}} {{.RestartCount}}' flaky)" = "exited 3" ] && break
  sleep 1
done
podman logs flaky
podman inspect --format '{{.RestartCount}}' flaky > /root/labs/02/flaky-restarts.txt
podman rm flaky
podman ps -a --format '{{.Names}}\t{{.Status}}'
```

</details>
