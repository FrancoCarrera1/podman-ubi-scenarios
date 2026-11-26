# Run a detached container and read its logs

Start a long-running container in the background:

- name: `ticker`
- image: `registry.access.redhat.com/ubi10/ubi-minimal`
- command: a shell loop that prints `tick HH:MM:SS` every 2 seconds **and** appends the same
  line to `/tmp/ticks.log` inside the container:

  ```
  sh -c 'while true; do echo "tick $(date +%T)" | tee -a /tmp/ticks.log; sleep 2; done'
  ```

Then explore its logs:

1. Show only the last 3 lines, then only what was written in the last 10 seconds.
2. Follow the log live (`-f`) and stop following with `Ctrl+C`. The container keeps running.
3. Save **exactly the last 5 log lines** to `/root/labs/02/last5.log`.
4. List running containers with a custom `--format` showing name, image and status.

<details><summary>Hint</summary>

`-d` detaches, `--name` names it. Everything after the image name is the command.

```
podman logs --tail 3 ticker
podman logs --since 10s ticker
podman logs -f ticker
```{{exec}}

`podman ps --format` takes a Go template, for example
`'{{.Names}}\t{{.Image}}\t{{.Status}}'`. Wait ~10 seconds before saving the last 5 lines
so there are enough of them.

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name ticker registry.access.redhat.com/ubi10/ubi-minimal \
  sh -c 'while true; do echo "tick $(date +%T)" | tee -a /tmp/ticks.log; sleep 2; done'
sleep 12
podman logs --tail 3 ticker
podman logs --since 10s ticker
timeout 5 podman logs -f ticker || true
podman logs --tail 5 ticker > /root/labs/02/last5.log
podman ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}'
```

</details>
