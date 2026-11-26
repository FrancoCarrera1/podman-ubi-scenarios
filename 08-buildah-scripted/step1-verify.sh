#!/bin/bash
buildah containers --format '{{.ContainerName}}' | grep -qx tools08 \
  || { echo "No buildah working container named tools08 (buildah from --name tools08 ...)"; exit 1; }
buildah run tools08 -- rpm -q jq >/dev/null 2>&1 || { echo "jq is not installed in tools08"; exit 1; }
buildah run tools08 -- test -x /usr/local/bin/agent-check 2>/dev/null \
  || { echo "/usr/local/bin/agent-check is missing or not executable in tools08"; exit 1; }
out=$(buildah run tools08 -- /usr/local/bin/agent-check 2>/dev/null)
[ "$(jq -r .tool <<<"$out" 2>/dev/null)" = agent-check ] || { echo "agent-check does not run inside tools08"; exit 1; }
echo "Working container tools08 has jq and agent-check"
