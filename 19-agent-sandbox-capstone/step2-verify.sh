#!/bin/bash
R=localhost:9900/sandbox/agent-sandbox
f=/root/labs/19/agent-sandbox.digest
[ -s $f ] || { echo "$f is missing: push with --digestfile"; exit 1; }
want=$(tr -d '[:space:]' < $f)
got=$(skopeo inspect --no-tags --format '{{.Digest}}' docker://$R:1.0.0 2>/dev/null) || { echo "$R:1.0.0 is not in the registry yet"; exit 1; }
[ "$got" = "$want" ] || { echo "Registry has $got for :1.0.0 but $f says $want"; exit 1; }
curl -s http://localhost:9900/v2/sandbox/agent-sandbox/tags/list | jq -e --arg t "${want/:/-}.sig" '.tags | index($t)' >/dev/null \
  || { echo "No sigstore signature attached to $want (push with --sign-by-sigstore-private-key, use-sigstore-attachments)"; exit 1; }
jq -e '.transports.docker | to_entries[] | select(.key | startswith("localhost:9900")) | .value[] | select(.type == "sigstoreSigned")' \
  /etc/containers/policy.json >/dev/null 2>&1 \
  || { echo "policy.json has no sigstoreSigned requirement scoped to localhost:9900"; exit 1; }
t=$(mktemp -d)
if ! skopeo copy -q docker://$R@$want dir:$t/ok >/dev/null 2>&1; then
  rm -rf $t; echo "Pulling your signed image by digest is rejected: check keyPath and the registries.d file"; exit 1
fi
if skopeo copy -q docker://$R:latest dir:$t/bad >/dev/null 2>&1; then
  rm -rf $t; echo "The unsigned :latest imposter can still be pulled: the policy is not enforced"; exit 1
fi
rm -rf $t
echo "Signed $want is accepted; the unsigned imposter is rejected"
