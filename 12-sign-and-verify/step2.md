# Push a signed image, and an unsigned one

1. Run `docker.io/library/registry:2` as **`s12-registry`** on host port **9200**
   (plain HTTP in this lab, so use `--tls-verify=false` on push/pull against it).
2. Build `/root/labs/12/image` as **`localhost:9200/team/agent-sandbox:1.0`** and push it
   **signed** with your sigstore private key and passphrase file.
3. Now play the colleague who pushes from a laptop: build the same Containerfile with
   `--build-arg VARIANT=dev` as **`localhost:9200/team/agent-sandbox:dev-unsigned`** and push
   it **without** signing.
4. List the repository's tags. Next to `1.0` there's a tag `sha256-<digest>.sig`: that is the
   signature, stored in the registry the same way cosign stores it.

<details><summary>Hint</summary>

```
podman push --help | grep -i sign
```{{exec}}

The registry's own tag list (no Podman involved):

```
curl -s http://localhost:9200/v2/team/agent-sandbox/tags/list | jq
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name s12-registry -p 9200:5000 docker.io/library/registry:2
podman build -t localhost:9200/team/agent-sandbox:1.0 /root/labs/12/image
curl -s -o /dev/null -m 2 --retry 15 --retry-all-errors --retry-delay 1 http://localhost:9200/v2/
podman push --tls-verify=false \
  --sign-by-sigstore-private-key /root/labs/12/keys/lab12.private \
  --sign-passphrase-file /root/labs/12/keys/passphrase \
  localhost:9200/team/agent-sandbox:1.0
podman build --build-arg VARIANT=dev -t localhost:9200/team/agent-sandbox:dev-unsigned /root/labs/12/image
podman push --tls-verify=false localhost:9200/team/agent-sandbox:dev-unsigned
curl -s http://localhost:9200/v2/team/agent-sandbox/tags/list | jq
skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' docker://localhost:9200/team/agent-sandbox:1.0
```

</details>
