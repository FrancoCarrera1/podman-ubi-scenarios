#!/bin/bash
img=localhost/greeter:1.0
podman image exists $img || { echo "Image $img does not exist (redo step 1)"; exit 1; }
cfg() { podman image inspect --format "$1" $img; }
[ "$(cfg '{{.Config.User}}')" = 1001 ] || { echo "the image should run as USER 1001, it runs as '$(cfg '{{.Config.User}}')'"; exit 1; }
[ "$(cfg '{{.Config.WorkingDir}}')" = /app ] || { echo "WORKDIR should be /app, is '$(cfg '{{.Config.WorkingDir}}')'"; exit 1; }
[ "$(cfg '{{json .Config.Entrypoint}}')" = '["/app/greet.sh"]' ] \
  || { echo "ENTRYPOINT should be [\"/app/greet.sh\"], is $(cfg '{{json .Config.Entrypoint}}')"; exit 1; }
[ "$(cfg '{{json .Config.Cmd}}')" = '["world"]' ] || { echo "CMD should be [\"world\"], is $(cfg '{{json .Config.Cmd}}')"; exit 1; }
cfg '{{range $p, $v := .Config.ExposedPorts}}{{$p}} {{end}}' | grep -qw 8080/tcp || { echo "the image does not EXPOSE 8080"; exit 1; }
owner=$(podman run --rm --entrypoint stat $img -c %u:%g /app/greet.sh 2>/dev/null)
[ "$owner" = 1001:0 ] || { echo "/app/greet.sh should be owned by 1001:0 (COPY --chown=1001:0), it is '$owner'"; exit 1; }
out=$(podman run --rm $img 2>&1)
[ "$(jq -r '.greeting + " " + .uid' <<<"$out" 2>/dev/null)" = "Hello, world! 1001" ] \
  || { echo "podman run --rm $img should print the world greeting as uid 1001, got: $out"; exit 1; }
echo "greeter runs as 1001 from /app with ENTRYPOINT + default CMD"
