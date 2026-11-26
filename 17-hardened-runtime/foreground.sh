#!/bin/bash
# Shown in the Killercoda terminal while setup.sh runs in the background.
echo -n "Preparing your lab (installing podman, pulling UBI images)"
while [ ! -f /tmp/.lab-ready ]; do echo -n "."; sleep 2; done
echo
echo "Lab ready. podman $(podman --version | awk '{print $3}')"
cd "$(ls -d /root/labs/* 2>/dev/null | head -1 || echo /root)"
