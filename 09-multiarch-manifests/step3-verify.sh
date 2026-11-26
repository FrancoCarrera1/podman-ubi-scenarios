#!/bin/bash
f=/root/labs/09/runs.txt
[ -s "$f" ] || { echo "$f is missing or empty"; exit 1; }
grep -q 'hello09 running on x86_64 .*built for linux/amd64' "$f" \
  || { echo "$f has no output from the linux/amd64 image (run it with --platform linux/amd64)"; exit 1; }
grep -q 'hello09 running on aarch64 .*built for linux/arm64' "$f" \
  || { echo "$f has no output from the linux/arm64 image (run it with --platform linux/arm64)"; exit 1; }
echo "Both platforms of hello09 ran from the registry: one natively, one under QEMU"
