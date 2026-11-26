#!/bin/bash
K=/root/labs/12/keys
[ -s "$K/passphrase" ] || { echo "$K/passphrase is missing or empty"; exit 1; }
[ "$(stat -c %a "$K/passphrase")" = 600 ] || { echo "$K/passphrase must be mode 600 (it is a secret)"; exit 1; }
grep -q 'BEGIN PUBLIC KEY' "$K/lab12.pub" 2>/dev/null || { echo "$K/lab12.pub is missing (skopeo generate-sigstore-key)"; exit 1; }
grep -Eq 'BEGIN ENCRYPTED (SIGSTORE|COSIGN) PRIVATE KEY' "$K/lab12.private" 2>/dev/null \
  || { echo "$K/lab12.private is missing or not an encrypted sigstore key"; exit 1; }
f=/etc/containers/registries.d/lab12.yaml
[ -f "$f" ] || { echo "$f does not exist"; exit 1; }
# no yq on the box: check the three keys appear in order, with the attachment flag set to true
awk '/^docker:/{a=1} a&&/^[[:space:]]+localhost:9200:/{b=1} b&&/^[[:space:]]+use-sigstore-attachments:[[:space:]]*true/{ok=1} END{exit !ok}' "$f" \
  || { echo "$f should set use-sigstore-attachments: true under docker: localhost:9200:"; exit 1; }
echo "Encrypted key pair ready and sigstore attachments enabled for localhost:9200"
