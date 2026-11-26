# Inspect and run each platform

A client normally picks the entry that matches its own platform. You can override that to check
the other one, which is how you test the arm64 image on an amd64 CI runner and the other way round.

1. With `skopeo inspect`, print the **architecture and digest** of each platform's image in
   `localhost:8900/team/hello09:1.0`.
2. Run the image from the registry once with `--platform linux/amd64` and once with
   `--platform linux/arm64`. Append both outputs to **`/root/labs/09/runs.txt`**.
   One of the two runs under QEMU. `uname -m` inside it reports the *emulated* CPU.

<details><summary>Hint</summary>

`skopeo inspect` takes `--override-arch arm64` (and `--override-os linux`) to choose the
list entry. Without `--raw`, it shows that single image.

Both runs use the same name. Add `--pull=always` so Podman fetches the right platform each time
and doesn't reuse the image it pulled just before.

</details>

<details><summary>Solution</summary>

```bash
ref=docker://localhost:8900/team/hello09:1.0
for arch in amd64 arm64; do
  skopeo inspect --no-tags --tls-verify=false --override-os linux --override-arch "$arch" \
    --format "$arch: {{.Architecture}} {{.Digest}}" "$ref"
done
: > /root/labs/09/runs.txt
for p in linux/amd64 linux/arm64; do
  podman run --rm --tls-verify=false --pull=always --platform "$p" localhost:8900/team/hello09:1.0 \
    | tee -a /root/labs/09/runs.txt
done
```

</details>
