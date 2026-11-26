#!/bin/bash
podman image exists localhost/hello07:builder \
  || { echo "localhost/hello07:builder not found: build it with --target builder"; exit 1; }
fin=$(podman image inspect --format '{{.Size}}' localhost/hello07:1.0 2>/dev/null) \
  || { echo "localhost/hello07:1.0 not found"; exit 1; }
bld=$(podman image inspect --format '{{.Size}}' localhost/hello07:builder)
[ $((fin * 10)) -lt "$bld" ] \
  || { echo "Final image ($((fin/1000000)) MB) should be far smaller than the builder ($((bld/1000000)) MB)"; exit 1; }
[ "$(podman inspect --format '{{.State.Running}}' hello07 2>/dev/null)" = true ] \
  || { echo "Container hello07 is not running"; exit 1; }
podman inspect --format '{{.ImageName}}' hello07 | grep -q 'hello07:1.0' \
  || { echo "Container hello07 should run localhost/hello07:1.0"; exit 1; }
for _ in 1 2 3 4 5; do body=$(curl -s --max-time 2 http://localhost:8700/) && [ -n "$body" ] && break; sleep 1; done
grep -q 'uid=1001' <<<"$body" || { echo "http://localhost:8700/ should answer as uid=1001, got: ${body:-no answer}"; exit 1; }
echo "hello07 answers on 8700 as uid 1001; final $((fin/1000000)) MB vs builder $((bld/1000000)) MB"
