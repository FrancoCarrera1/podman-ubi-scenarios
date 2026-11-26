# Query anything with inspect --format

`podman inspect NAME` prints a big JSON document. `--format` takes a Go template, so you can
pull out exactly the field you need (perfect for scripts and verify checks).

Write these three files:

1. `/root/labs/03/web03.ip`: just the IP address of `web03` on the default network.
   Then prove it is reachable from the host: `curl http://THAT_IP:8080/` (no `-p` involved).
2. `/root/labs/03/web03.port`: the output of `podman port` for `web03`.
3. `/root/labs/03/cfg03.env`: only the `APP_*` variables of `cfg03`, one `KEY=value` per
   line, taken from `podman inspect` (not from `exec`). Notice that **anyone who can run
   `podman inspect` sees every env var**. That is why secrets do not belong in `-e`.

Explore while you are at it: `{{.Config.User}}` of web03, `{{json .Mounts}}`
(empty for now, scenario 04 fills it), and `{{.HostConfig.PortBindings}}`.

<details><summary>Hint</summary>

Use `podman inspect web03 | less` (or `| jq`) to find the path to a field. The IP is in
`.NetworkSettings.IPAddress`. For lists, use `range`:

```
podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' cfg03
```{{exec}}

then filter with `grep '^APP_'`.

</details>

<details><summary>Solution</summary>

```bash
podman inspect --format '{{.NetworkSettings.IPAddress}}' web03 > /root/labs/03/web03.ip
curl -s "http://$(cat /root/labs/03/web03.ip):8080/"
podman port web03 > /root/labs/03/web03.port
podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' cfg03 | grep '^APP_' > /root/labs/03/cfg03.env
cat /root/labs/03/web03.ip /root/labs/03/web03.port /root/labs/03/cfg03.env
podman inspect --format 'user={{.Config.User}} mounts={{json .Mounts}} ports={{.HostConfig.PortBindings}}' web03
```

</details>
