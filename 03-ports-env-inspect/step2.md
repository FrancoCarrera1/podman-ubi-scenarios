# Configure a container with env vars

Images should be generic; the environment makes them specific. Run a small config demo:

- name `cfg03`, image `registry.access.redhat.com/ubi10/ubi-minimal`, detached,
  command `sleep infinity`
- load every variable in `/root/labs/03/app.env` with `--env-file`
- add `APP_OWNER=platform-team` with `-e`
- override the file's `APP_LOG_LEVEL=debug` with `-e APP_LOG_LEVEL=info`

Then check the result from inside: `podman exec cfg03 printenv`.

Which value wins when the same key appears in `--env-file` and `-e`? Find out (the
verify expects `info`).

<details><summary>Hint</summary>

Both flags can be combined and repeated. Look at the file first:

```
cat /root/labs/03/app.env
```{{exec}}

Before running it for real, try `podman run --rm --env-file ... IMAGE printenv` to see the
environment of a throwaway container.

</details>

<details><summary>Solution</summary>

```bash
cat /root/labs/03/app.env
podman run -d --name cfg03 \
  --env-file /root/labs/03/app.env \
  -e APP_OWNER=platform-team \
  -e APP_LOG_LEVEL=info \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec cfg03 printenv APP_MODE APP_OWNER APP_LOG_LEVEL
```

</details>
