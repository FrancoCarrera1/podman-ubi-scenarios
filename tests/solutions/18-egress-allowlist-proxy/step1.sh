#!/bin/bash
set -euo pipefail
cd /root/labs/18/proxy

cat > allowlist/domains.txt <<'EOF'
# Model APIs
api.anthropic.com
api.openai.com
# Package registry
registry.npmjs.org
# Lab test target (a leading dot = the domain and all its subdomains)
.redhat.com
EOF

cat > squid.conf <<'EOF'
http_port 3128

# The guest list, one domain per line
acl allowed_domains dstdomain "/etc/squid/allowlist/domains.txt"
acl Safe_ports port 80 443
acl CONNECT method CONNECT

http_access deny !Safe_ports
http_access deny CONNECT !Safe_ports
http_access allow allowed_domains
http_access deny all

# A doorman, not a cache, and it does not leak the agent's internal IP
cache deny all
forwarded_for delete

# Non-root on a read-only root: PID file in /tmp, quick shutdown, logs to the container log
pid_filename /tmp/squid.pid
shutdown_lifetime 1 seconds
coredump_dir /tmp
access_log stdio:/dev/stdout
cache_log stdio:/dev/stderr
EOF

cat > Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal
RUN microdnf install -y --nodocs squid && microdnf clean all
COPY squid.conf /etc/squid/squid.conf
COPY allowlist/ /etc/squid/allowlist/
USER squid
EXPOSE 3128
ENTRYPOINT ["/usr/sbin/squid", "-N", "-f", "/etc/squid/squid.conf"]
EOF

podman build -t localhost/egress-proxy:1.0 .
podman run --rm --entrypoint /usr/sbin/squid localhost/egress-proxy:1.0 -k parse -f /etc/squid/squid.conf 2>&1 | tail -3
