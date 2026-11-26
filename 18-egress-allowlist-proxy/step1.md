# Build the doorman image

In `/root/labs/18/proxy/` create three files and build **`localhost/egress-proxy:1.0`**:

1. **`allowlist/domains.txt`**: the guest list. Include `api.anthropic.com`,
   `api.openai.com`, `registry.npmjs.org`, and `.redhat.com` (the domain this lab tests
   with).
2. **`squid.conf`**:
   - listen on port `3128`
   - an `acl` of type `dstdomain` that reads the guest list file
   - allow only ports 80 and 443, allow the guest list, then `http_access deny all`
   - no caching
   - Squid will run as non-root on a read-only root filesystem, so put the PID file and
     core dumps in `/tmp`
   - send the access log to stdout and the cache log to stderr, so `podman logs` shows them
3. **`Containerfile`**: `FROM registry.access.redhat.com/ubi10/ubi-minimal`, install
   `squid` with `microdnf`, copy in both files, switch to the `squid` user, and run Squid
   in the foreground (`squid -N`).

Check the image: the config must parse, and the image's user must not be root.

<details><summary>Hint</summary>

Squid evaluates `http_access` lines **top to bottom, and the first match wins**. Put the
deny rules first, then `allow allowed_domains`, and finish with `deny all`.

Paths in an acl must be in double quotes: `acl NAME dstdomain "/path/file"`. In the file,
a leading dot (`.redhat.com`) matches the domain and every subdomain. Don't list both
`.anthropic.com` and `api.anthropic.com`: Squid warns about overlapping entries.

`stdio:/dev/stdout` is the Squid syntax for "write the log to this file descriptor".

```
podman run --rm --entrypoint /usr/sbin/squid localhost/egress-proxy:1.0 -k parse -f /etc/squid/squid.conf
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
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
```

</details>
