#!/bin/bash
set -euo pipefail
loginctl enable-linger student
loginctl show-user student -p Linger
U=$(id -u student)
for _ in $(seq 1 30); do [ -S "/run/user/$U/bus" ] && break; sleep 1; done
systemctl is-active "user@$U.service"
ls -l "/run/user/$U"
