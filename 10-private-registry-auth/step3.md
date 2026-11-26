# Push a team image and read it back with credentials

1. Build `/root/labs/10/image/Containerfile` (it's based on `ubi10/ubi-minimal`) as
   **`localhost:9000/team/agent-base:1.0`**. In Harbor, `team` would be the project.
2. Push it. No `--tls-verify=false`: the CA in `certs.d` does the job.
3. Delete the local copy and **pull it back** from the registry, then run it.
4. Use `skopeo` to read the image's labels and digest straight from the registry. Then
   prove that anonymous access is refused: `skopeo inspect --no-creds ...` must fail.

<details><summary>Hint</summary>

`skopeo` reads the same `certs.d` and auth file as Podman. To pass credentials explicitly
(as a CI job without a prior login would), use `--creds robot-ci:PASSWORD`, or
`--authfile FILE`.

List what's in the registry over the API:

```
curl -s --cacert /root/labs/10/certs/ca.crt -u "robot-ci:$(cat /root/labs/10/robot-ci.password)" https://localhost:9000/v2/_catalog
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman build -t localhost:9000/team/agent-base:1.0 /root/labs/10/image
podman push localhost:9000/team/agent-base:1.0
podman rmi localhost:9000/team/agent-base:1.0
podman pull localhost:9000/team/agent-base:1.0
podman run --rm localhost:9000/team/agent-base:1.0
skopeo inspect --no-tags --creds "robot-ci:$(cat /root/labs/10/robot-ci.password)" \
  --format '{{.Digest}} {{index .Labels "org.opencontainers.image.title"}}' \
  docker://localhost:9000/team/agent-base:1.0
skopeo inspect --no-tags --no-creds docker://localhost:9000/team/agent-base:1.0 || echo "anonymous pull refused, as it should be"
```

</details>
