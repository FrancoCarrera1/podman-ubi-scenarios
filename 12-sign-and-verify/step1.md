# Create a signing key and point Podman at sigstore attachments

1. Create a random passphrase in `/root/labs/12/keys/passphrase`, readable by root only
   (mode `600`). Using a file keeps signing non-interactive, the way CI needs it.
2. Generate a sigstore key pair with the prefix `/root/labs/12/keys/lab12`, protected by that
   passphrase. You get `lab12.private` and `lab12.pub`.
3. Tell Podman/Skopeo to store and look for sigstore signatures **as registry attachments**
   for `localhost:9200` by creating `/etc/containers/registries.d/lab12.yaml`:

```yaml
docker:
  localhost:9200:
    use-sigstore-attachments: true
```

<details><summary>Hint</summary>

`openssl rand -base64 24` makes a decent passphrase; run it under `umask 077` so the file
is created private. Then:

```
skopeo generate-sigstore-key --help
```{{exec}}

`registries.d` matches by scope (`host[:port][/namespace...]`), just like `policy.json`. Look at
the vendor files under `/etc/containers/registries.d/`: some distros already enable
sigstore attachments for `registry.access.redhat.com` to verify Red Hat's own signatures.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/12/keys
(umask 077; openssl rand -base64 24 > passphrase)
skopeo generate-sigstore-key --output-prefix /root/labs/12/keys/lab12 \
  --passphrase-file /root/labs/12/keys/passphrase
ls -l /root/labs/12/keys
mkdir -p /etc/containers/registries.d
cat > /etc/containers/registries.d/lab12.yaml <<'EOF'
docker:
  localhost:9200:
    use-sigstore-attachments: true
EOF
```

</details>
