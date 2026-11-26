#!/bin/bash
set -euo pipefail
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
