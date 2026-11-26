#!/bin/bash
R=docker://localhost:9100/team/agent-tools; f=/root/labs/11/agent-tools-1.0.0.digest
regs=$(podman info --format json | jq '.registries')
[ "$(jq -r '.["localhost:9100"].Insecure // false' <<<"$regs")" = true ] \
  || { echo "localhost:9100 is not marked insecure in a registries.conf(.d) [[registry]] entry"; exit 1; }
# Scoped means: no real (non-loopback) registry, and no catch-all entry, lost its TLS checks
bad=$(jq -r '[to_entries[] | select((.value | type) == "object" and .value.Insecure == true)
  | .key | select(test("^(localhost|127\\.0\\.0\\.1)(:[0-9]+)?(/|$)") | not)] | join(" ")' <<<"$regs")
[ -z "$bad" ] || { echo "Only localhost:9100 should be insecure, but these are too: $bad"; exit 1; }
d100=$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:1.0.0" 2>/dev/null) \
  || { echo "skopeo still needs --tls-verify=false for localhost:9100: is the drop-in correct?"; exit 1; }
[ "$(tr -d '[:space:]' < "$f" 2>/dev/null)" = "$d100" ] \
  || { echo "$f should contain the registry digest of agent-tools:1.0.0 ($d100)"; exit 1; }
d101=$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:1.0.1" 2>/dev/null) \
  || { echo "agent-tools:1.0.1 is not pushed yet"; exit 1; }
[ "$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:sha-8d41e07" 2>/dev/null)" = "$d101" ] \
  || { echo "sha-8d41e07 should point at the 1.0.1 digest"; exit 1; }
[ "$(skopeo inspect --no-tags --format '{{.Digest}}' "$R:latest")" = "$d101" ] \
  || { echo "latest should have moved to the 1.0.1 digest"; exit 1; }
[ "$d100" != "$d101" ] || { echo "1.0.0 and 1.0.1 have the same digest: rebuild with --build-arg VERSION=1.0.1"; exit 1; }
out=$(podman run --rm "localhost:9100/team/agent-tools@$d100" 2>/dev/null)
[ "$out" = "agent-tools 1.0.0" ] || { echo "Running by the 1.0.0 digest should print 'agent-tools 1.0.0'"; exit 1; }
echo "latest moved to $d101; the pinned digest still runs 1.0.0"
