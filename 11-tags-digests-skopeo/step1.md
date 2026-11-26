# Push one release under three tags

1. Run `docker.io/library/registry:2` as **`s11-registry`**, publishing host port **9100**
   to port 5000, with `REGISTRY_STORAGE_DELETE_ENABLED=true` (you'll delete in step 3).
   This registry speaks **plain HTTP**.
2. Build `/root/labs/11/image` with `--build-arg VERSION=1.0.0` and give the image three tags
   in `localhost:9100/team/agent-tools`: **`1.0.0`**, **`sha-3f9c2ab`** (see `releases.txt`)
   and **`latest`**.
3. Push all three tags. For now, tell Podman explicitly that this one push may use plain
   HTTP: `--tls-verify=false`.
4. List the tags in the registry with `skopeo list-tags`, then check that all three
   tags point at the **same digest**.

<details><summary>Hint</summary>

`podman build -t A -t B -t C` sets several tags at once; `podman tag` adds more later.
Skopeo needs `--tls-verify=false` too, for now:

```
skopeo list-tags --tls-verify=false docker://localhost:9100/team/agent-tools
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run -d --name s11-registry -p 9100:5000 \
  -e REGISTRY_STORAGE_DELETE_ENABLED=true docker.io/library/registry:2
podman build --build-arg VERSION=1.0.0 \
  -t localhost:9100/team/agent-tools:1.0.0 \
  -t localhost:9100/team/agent-tools:sha-3f9c2ab \
  -t localhost:9100/team/agent-tools:latest /root/labs/11/image
curl -s -o /dev/null -m 2 --retry 15 --retry-all-errors --retry-delay 1 http://localhost:9100/v2/
for t in 1.0.0 sha-3f9c2ab latest; do
  podman push --tls-verify=false localhost:9100/team/agent-tools:$t
done
skopeo list-tags --tls-verify=false docker://localhost:9100/team/agent-tools
for t in 1.0.0 sha-3f9c2ab latest; do
  echo "$t $(skopeo inspect --no-tags --tls-verify=false --format '{{.Digest}}' docker://localhost:9100/team/agent-tools:$t)"
done
```

</details>
