#!/bin/bash
a=/root/labs/07/hello07-1.0.oci.tar
[ -s "$a" ] || { echo "$a is missing"; exit 1; }
list=$(tar -tf "$a" 2>/dev/null)
grep -qx 'oci-layout' <<<"$list" && grep -qx 'index.json' <<<"$list" \
  || { echo "$a is not an OCI archive (save with --format oci-archive)"; exit 1; }
# Follow index.json -> manifest -> config: its digest is the image ID
man=$(tar -xOf "$a" index.json | jq -r '.manifests[0].digest')
cfg=$(tar -xOf "$a" "blobs/sha256/${man#sha256:}" | jq -r '.config.digest')
id=$(podman image inspect --format '{{.Id}}' localhost/hello07:1.0 2>/dev/null) \
  || { echo "localhost/hello07:1.0 is not in local storage: podman load the archive"; exit 1; }
[ "sha256:$id" = "$cfg" ] || { echo "localhost/hello07:1.0 is not the image stored in $a"; exit 1; }
[ "$(podman inspect --format '{{.State.Running}}' hello07 2>/dev/null)" = true ] \
  || { echo "Container hello07 is not running: start it again from the loaded image"; exit 1; }
for _ in 1 2 3 4 5; do body=$(curl -s --max-time 2 http://localhost:8700/) && [ -n "$body" ] && break; sleep 1; done
grep -q 'hello07' <<<"$body" || { echo "http://localhost:8700/ does not answer"; exit 1; }
echo "The OCI archive round-trips: same image ID, hello07 serving again on 8700"
