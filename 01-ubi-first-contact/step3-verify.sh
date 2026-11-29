#!/bin/bash
f=/root/labs/01/release.txt
grep -qE "Red Hat Enterprise Linux release (10|9)" "$f" 2>/dev/null \
  || { echo "$f should contain the RHEL 10 release string from inside ubi-minimal"; exit 1; }
left=$(podman ps -aq --filter ancestor=registry.access.redhat.com/ubi10/ubi-minimal:latest)
[ -z "$left" ] || { echo "Leftover ubi-minimal containers: $left (use --rm, or podman rm them)"; exit 1; }
echo "Release captured and no leftover containers"
