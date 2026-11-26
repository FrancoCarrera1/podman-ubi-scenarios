# Require signatures for this registry only

Signing is pointless until something **refuses** unsigned images. That's `policy.json`. Its
`default` applies to everything without a more specific entry, so don't touch it (and keep
any vendor entries such as Red Hat's). Add **one entry scoped to `localhost:9200`**.

1. Install the public key where trust material belongs: `/etc/pki/containers/lab12.pub`.
2. Add this entry under `transports.docker` in `/etc/containers/policy.json`, leaving
   everything else as it is:

```json
"localhost:9200": [
  { "type": "sigstoreSigned", "keyPath": "/etc/pki/containers/lab12.pub" }
]
```

3. Delete your local copies of both images and pull them again:
   `:1.0` must pull, and `:dev-unsigned` must be **rejected** with
   *"A signature was required, but no signature exists"*.

<details><summary>Hint</summary>

Edit JSON with `jq` instead of an editor, writing to a temp file first so a typo can't leave
you with a broken policy (which breaks **every** pull):

```
jq '.transports.docker["localhost:9200"] = [...]' /etc/containers/policy.json
```

See the result as Podman understands it:

```
podman image trust show
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
mkdir -p /etc/pki/containers
cp /root/labs/12/keys/lab12.pub /etc/pki/containers/lab12.pub
jq '.transports.docker["localhost:9200"] = [{"type": "sigstoreSigned", "keyPath": "/etc/pki/containers/lab12.pub"}]' \
  /etc/containers/policy.json > /root/labs/12/policy.json.new
cp /root/labs/12/policy.json.new /etc/containers/policy.json
jq '.transports.docker["localhost:9200"]' /etc/containers/policy.json
podman rmi localhost:9200/team/agent-sandbox:1.0 localhost:9200/team/agent-sandbox:dev-unsigned
podman pull --tls-verify=false localhost:9200/team/agent-sandbox:1.0
if podman pull --tls-verify=false localhost:9200/team/agent-sandbox:dev-unsigned; then
  echo "unsigned image was accepted: check policy.json"; exit 1
else
  echo "unsigned image rejected, as intended"
fi
```

</details>
