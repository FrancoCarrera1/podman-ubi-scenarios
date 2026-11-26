#!/bin/bash
img=localhost/app06:1.4.2
base=registry.access.redhat.com/ubi10/python-312-minimal:latest
layers() { podman image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' "$1" | grep .; }
podman image exists "$img" || { echo "Image $img not found"; exit 1; }
v=$(podman image inspect --format '{{index .Labels "org.opencontainers.image.version"}}' "$img")
[ "$v" = "1.4.2" ] || { echo "Label org.opencontainers.image.version on $img is '$v', expected 1.4.2"; exit 1; }
if podman image exists localhost/app06:b; then
  nbase=$(layers "$base" | wc -l)
  shared=$(paste -d' ' <(layers localhost/app06:b) <(layers "$img") | awk '$1!=$2{exit} {n++} END{print n+0}')
  [ "$shared" -ge $((nbase + 2)) ] \
    || { echo "The pip layer was rebuilt for $img: move ARG/LABEL/ENV below the pip install step"; exit 1; }
fi
grep -q 'pip install' /root/labs/06/history.txt 2>/dev/null \
  || { echo "/root/labs/06/history.txt should contain the podman history of $img"; exit 1; }
[ "$(podman inspect --format '{{.State.Running}}' app06 2>/dev/null)" = true ] \
  || { echo "Container app06 is not running"; exit 1; }
for _ in 1 2 3 4 5; do
  body=$(curl -s --max-time 2 http://localhost:8600/) && [ -n "$body" ] && break; sleep 1
done
[ "$(jq -r .version <<<"$body" 2>/dev/null)" = "1.4.2" ] \
  || { echo "http://localhost:8600/ should report version 1.4.2, got: ${body:-no answer}"; exit 1; }
echo "Version 1.4.2 is stamped in the label and the app, and the dependency layer came from cache"
