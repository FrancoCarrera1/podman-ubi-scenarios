#!/bin/bash
base=registry.access.redhat.com/ubi10/python-312-minimal:latest
layers() { podman image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' "$1" | grep .; }
for t in a b; do
  podman image exists "localhost/app06:$t" || { echo "Image localhost/app06:$t not found"; exit 1; }
done
srcA=$(podman run --rm --entrypoint cat localhost/app06:a app.py 2>/dev/null)
srcB=$(podman run --rm --entrypoint cat localhost/app06:b app.py 2>/dev/null)
[ "$srcA" != "$srcB" ] || { echo "app.py is identical in :a and :b: edit app.py, then build :b"; exit 1; }
podman run --rm --entrypoint python localhost/app06:b -c 'import flask' 2>/dev/null \
  || { echo "Flask is not installed in localhost/app06:b"; exit 1; }
nbase=$(layers "$base" | wc -l)
shared=$(paste -d' ' <(layers localhost/app06:a) <(layers localhost/app06:b) | awk '$1!=$2{exit} {n++} END{print n+0}')
if [ "$shared" -lt $((nbase + 2)) ]; then
  echo ":a and :b share only $shared layers (base has $nbase): copy requirements.txt and pip install BEFORE COPY . ."; exit 1
fi
echo "The dependency layers were reused: :a and :b share $shared layers, only the source layer differs"
