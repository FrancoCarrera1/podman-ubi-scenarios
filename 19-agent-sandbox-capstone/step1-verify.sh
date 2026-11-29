#!/bin/bash
img=localhost:9900/sandbox/agent-sandbox:1.0.0
podman image exists $img || { echo "Image $img not built yet"; exit 1; }
lbl() { podman image inspect $img --format "{{index .Labels \"$1\"}}"; }
case "$(lbl name)" in ubi10/ubi-minimal|ubi9/ubi-minimal) ;; *) false;; esac || { echo "Build FROM registry.access.redhat.com/ubi10/ubi-minimal"; exit 1; }
for k in title version description source; do
  [ -n "$(lbl org.opencontainers.image.$k)" ] || { echo "Missing label org.opencontainers.image.$k"; exit 1; }
done
[ "$(lbl org.opencontainers.image.version)" = 1.0.0 ] || { echo "org.opencontainers.image.version should be 1.0.0"; exit 1; }
case "$(podman image inspect $img --format '{{.Config.User}}')" in
  agent|1000|agent:*|1000:*) ;; *) echo "The image should run as the agent user (USER agent)"; exit 1;; esac
[ -n "$(podman image inspect $img --format '{{.Config.Entrypoint}}{{.Config.Cmd}}' | tr -d '[]')" ] \
  || { echo "Give the image a long-lived ENTRYPOINT, e.g. [\"sleep\", \"infinity\"]"; exit 1; }
podman image history --no-trunc --format '{{.CreatedBy}}' $img | grep -q INSTALL_AGENT_CLIS \
  || { echo "Add the build argument INSTALL_AGENT_CLIS (default false) and use it in a RUN"; exit 1; }
out=$(podman run --rm --entrypoint sh $img -c 'echo "$(id -un) $(id -u) $(stat -c %U /workspace)"; node --version && npm --version && git --version && jq --version' 2>&1) \
  || { echo "node, npm, git and jq must all work in $img: $(tail -1 <<<"$out")"; exit 1; }
[ "$(head -1 <<<"$out")" = "agent 1000 agent" ] \
  || { echo "Expected user agent (uid 1000) owning /workspace, got: $(head -1 <<<"$out")"; exit 1; }
echo "agent-sandbox:1.0.0 built: non-root agent, Node $(sed -n 2p <<<"$out"), git, jq, OCI labels"
