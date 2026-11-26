# Scope the insecure registry and pin by digest

Typing `--tls-verify=false` everywhere is error-prone, and putting it in scripts is how it
leaks into production. If you must use a plain-HTTP registry, mark **only that host** as
insecure in a drop-in file:

```toml
# /etc/containers/registries.conf.d/50-lab11-insecure.conf
[[registry]]
location = "localhost:9100"
insecure = true
```

1. Create that drop-in. From now on, no `--tls-verify=false` for `localhost:9100`, and every
   other registry still requires valid TLS.
2. Save the **manifest digest** of `agent-tools:1.0.0` (just `sha256:...`) to
   `/root/labs/11/agent-tools-1.0.0.digest`, and run the image **by digest**
   (`localhost:9100/team/agent-tools@sha256:...`).
3. Ship release **1.0.1**: build with `VERSION=1.0.1`, tag it `1.0.1`, `sha-8d41e07` and
   `latest`, and push all three.
4. Show that `latest` moved to a new digest, while the digest you saved still runs 1.0.0.

<details><summary>Hint</summary>

`skopeo inspect --no-tags --format '{{.Digest}}' docker://...` gives the digest straight from
the registry. `podman push --digestfile FILE` writes it at push time.

Check that the drop-in is active:

```
podman info --format '{{json .Registries}}' | jq
```{{exec}}

A digest is computed from the *pushed* manifest (compressed layers). It isn't the local image
ID, so always take it from the registry or from `--digestfile`.

</details>

<details><summary>Solution</summary>

```bash
mkdir -p /etc/containers/registries.conf.d
cat > /etc/containers/registries.conf.d/50-lab11-insecure.conf <<'EOF'
[[registry]]
location = "localhost:9100"
insecure = true
EOF
podman info --format '{{json .Registries}}' | jq '.["localhost:9100"]'
skopeo inspect --no-tags --format '{{.Digest}}' \
  docker://localhost:9100/team/agent-tools:1.0.0 > /root/labs/11/agent-tools-1.0.0.digest
podman run --rm "localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)"
podman build --build-arg VERSION=1.0.1 \
  -t localhost:9100/team/agent-tools:1.0.1 \
  -t localhost:9100/team/agent-tools:sha-8d41e07 \
  -t localhost:9100/team/agent-tools:latest /root/labs/11/image
for t in 1.0.1 sha-8d41e07 latest; do podman push localhost:9100/team/agent-tools:$t; done
skopeo inspect --no-tags --format '{{.Digest}}' docker://localhost:9100/team/agent-tools:latest
podman run --rm localhost:9100/team/agent-tools:latest
podman run --rm "localhost:9100/team/agent-tools@$(cat /root/labs/11/agent-tools-1.0.0.digest)"
```

</details>
