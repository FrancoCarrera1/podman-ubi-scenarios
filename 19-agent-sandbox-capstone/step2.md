# Push, sign and enforce

A digest tells you *which* image you have. A signature tells you *who* vouched for it.
Ship the image so that this VM refuses to run anything from the team registry that you
didn't sign.

1. Generate a sigstore key pair with `skopeo generate-sigstore-key`, prefix
   `/root/labs/19/signing/agent-sandbox`, protected by a passphrase file
   `/root/labs/19/signing/passphrase`.
2. Configure `localhost:9900` to store signatures as **sigstore attachments** (inside
   the registry) in a new file under `/etc/containers/registries.d/`.
3. Push `localhost:9900/sandbox/agent-sandbox:1.0.0` **signed** with that key, writing
   the pushed digest to **`/root/labs/19/agent-sandbox.digest`**.
4. Add **one** entry to `/etc/containers/policy.json`, scoped to `localhost:9900`:
   require `sigstoreSigned` with your public key. Edit it with `jq` and leave every
   other entry untouched.
5. Test the gate: pulling the unsigned imposter `:latest` must be **rejected**, and
   pulling your image **by digest** must succeed.

<details><summary>Hint</summary>

Push flags: `--sign-by-sigstore-private-key`, `--sign-passphrase-file`, `--digestfile`.

The registries.d file:

```
docker:
  localhost:9900:
    use-sigstore-attachments: true
```

With attachments on, the signature is stored as an extra tag named
`sha256-<digest>.sig`. Look for it:

```
curl -s http://localhost:9900/v2/sandbox/agent-sandbox/tags/list | jq
```{{exec}}

`policy.json` scopes go from specific to general: `registry/repo`, then `registry`, then
`default`. A key like `"localhost:9900"` under `.transports.docker` therefore covers only
that registry. Rewrite the file with `cat new > policy.json` rather than `mv`, so its
permissions (and SELinux label) stay as they were.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/19

# 1. A signing key pair. In real life it belongs to CI, and the passphrase lives in a secret store.
printf '%s\n' 'lab19-demo-passphrase' > signing/passphrase
chmod 600 signing/passphrase
skopeo generate-sigstore-key --output-prefix signing/agent-sandbox --passphrase-file signing/passphrase

# 2. Keep signatures in the registry itself, next to the image
cat > /etc/containers/registries.d/capstone-harbor-standin.yaml <<'EOF'
docker:
  localhost:9900:
    use-sigstore-attachments: true
EOF

# 3. Push + sign in one go, and record the digest that was pushed
podman push \
  --sign-by-sigstore-private-key signing/agent-sandbox.private \
  --sign-passphrase-file signing/passphrase \
  --digestfile agent-sandbox.digest \
  localhost:9900/sandbox/agent-sandbox:1.0.0
cat agent-sandbox.digest; echo

# 4. From now on, anything from localhost:9900 must carry a signature made by that key
jq --arg key /root/labs/19/signing/agent-sandbox.pub \
  '.transports.docker["localhost:9900"] = [{"type": "sigstoreSigned", "keyPath": $key}]' \
  /etc/containers/policy.json > policy.json.new
cat policy.json.new > /etc/containers/policy.json && rm policy.json.new

# 5. Test the gate both ways
podman pull localhost:9900/sandbox/agent-sandbox:latest || echo "REJECTED: the imposter is unsigned"
podman pull localhost:9900/sandbox/agent-sandbox@$(cat agent-sandbox.digest)
```

</details>
