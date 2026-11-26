# Build the agent-sandbox image

Write `/root/labs/19/agent/Containerfile` and build it as
**`localhost:9900/sandbox/agent-sandbox:1.0.0`**:

- `FROM registry.access.redhat.com/ubi10/ubi-minimal`
- install `nodejs`, `nodejs-npm`, `git-core` and `jq` (all from the free UBI 10 repos)
- create a user **`agent`** with UID **1000** and a home directory, and a
  **`/workspace`** directory owned by `agent`
- OCI labels `org.opencontainers.image.title`, `.version` (= `1.0.0`), `.description`,
  `.source`
- a build argument **`INSTALL_AGENT_CLIS`**, default `false`. When it's `true`, run
  `npm install -g @anthropic-ai/claude-code @openai/codex`. Leave it off here.
- run as `agent`, with `/workspace` as the working directory and a long-lived
  process (`sleep infinity`) as the entrypoint. Developers `podman exec` into the
  container to start the agent.

Check that the image runs as `agent` and that `node`, `npm`, `git` and `jq` work.

<details><summary>Hint</summary>

`ubi-minimal` doesn't include `useradd`. Install `shadow-utils` in the same `RUN` layer.
On RHEL 10, `npm` is packaged separately as `nodejs-npm`.

`ARG` values are visible to the `RUN` lines below them as environment variables.
`RUN if [ "$INSTALL_AGENT_CLIS" = "true" ]; then ...; fi` is a no-op when the argument
is off. Turning it on needs npm egress at **build** time, from CI and never from the
sandbox: `podman build --build-arg INSTALL_AGENT_CLIS=true ...`.

Override the entrypoint to look inside:

```
podman run --rm --entrypoint sh localhost:9900/sandbox/agent-sandbox:1.0.0 -c 'id; node --version'
```{{exec}}

```
podman image inspect localhost:9900/sandbox/agent-sandbox:1.0.0 --format '{{json .Labels}}' | jq
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cat > /root/labs/19/agent/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal

# Off by default: CI builds stay fast and need no npm egress.
# Turn on with: podman build --build-arg INSTALL_AGENT_CLIS=true ...
ARG INSTALL_AGENT_CLIS=false

LABEL org.opencontainers.image.title="agent-sandbox" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.description="Sandbox for AI coding agents: UBI 10, Node.js, git, jq, non-root" \
      org.opencontainers.image.source="https://git.example.com/platform/agent-sandbox"

RUN microdnf install -y --nodocs nodejs nodejs-npm git-core jq shadow-utils \
 && useradd --uid 1000 --create-home agent \
 && mkdir -p /workspace && chown agent:agent /workspace \
 && microdnf clean all

RUN if [ "$INSTALL_AGENT_CLIS" = "true" ]; then \
      npm install -g @anthropic-ai/claude-code @openai/codex && npm cache clean --force; \
    fi

USER agent
WORKDIR /workspace
ENTRYPOINT ["sleep", "infinity"]
EOF

podman build -t localhost:9900/sandbox/agent-sandbox:1.0.0 /root/labs/19/agent
podman run --rm --entrypoint sh localhost:9900/sandbox/agent-sandbox:1.0.0 \
  -c 'id; node --version; npm --version; git --version; jq --version; ls -ld /workspace'
```

</details>
