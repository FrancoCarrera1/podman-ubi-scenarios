#!/bin/bash
set -euo pipefail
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
