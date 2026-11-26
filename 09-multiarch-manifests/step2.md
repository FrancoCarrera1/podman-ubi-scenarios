# Push the whole list to a registry

1. Start a local registry container named **`registry09`** from `docker.io/library/registry:2`,
   publishing host port **8900** to its port 5000. It speaks plain HTTP, so use `--tls-verify=false`.
   In scenario 10 you'll put TLS and auth in front of a registry.
2. Push the manifest list **and all the images it references** to
   **`localhost:8900/team/hello09:1.0`**.
3. Read the raw list back from the registry with `skopeo inspect --raw`.

<details><summary>Hint</summary>

The destination needs a transport prefix: `docker://localhost:8900/team/hello09:1.0`.

Without `--all` only the list would be pushed, and clients would then find no images behind it
(older Podman releases default to that).

```
curl -s http://localhost:8900/v2/_catalog
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name registry09 -p 8900:5000 docker.io/library/registry:2
sleep 2
podman manifest push --all --tls-verify=false localhost/hello09:1.0 docker://localhost:8900/team/hello09:1.0
skopeo inspect --no-tags --raw --tls-verify=false docker://localhost:8900/team/hello09:1.0 | jq
```

</details>
