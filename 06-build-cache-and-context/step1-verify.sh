#!/bin/bash
img=localhost/app06:ctx
podman image exists "$img" || { echo "Image $img not found: build it from /root/labs/06/app"; exit 1; }
files=$(podman run --rm --entrypoint ls "$img" -A /opt/app-root/src 2>/dev/null) \
  || { echo "Could not list /opt/app-root/src in $img"; exit 1; }
grep -qx 'app.py' <<<"$files" || { echo "app.py is missing from /opt/app-root/src in $img (ignored too much?)"; exit 1; }
for bad in .env .git; do
  grep -qx -- "$bad" <<<"$files" && { echo "$bad is still inside $img: add it to .containerignore and rebuild"; exit 1; }
done
echo "$img contains the app but no .env and no .git"
