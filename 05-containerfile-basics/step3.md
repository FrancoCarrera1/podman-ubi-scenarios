# ENTRYPOINT vs CMD at run time

Same image, different behaviour, no rebuild:

1. **Override CMD:** run the image with the argument `Harbor` and save the output to
   `/root/labs/05/override.json`. The ENTRYPOINT stays, only `world` is replaced.
2. **Override ENTRYPOINT:** run the image with `--entrypoint id` and save the output to
   `/root/labs/05/id.txt`. Who are you inside the container?
3. Try `podman run --rm localhost/greeter:1.0 id`. Why do you get a greeting for "id"
   instead of the `id` output?
4. Use `--rm` for all of these: no containers from `greeter` may be left behind.

<details><summary>Hint</summary>

Everything after the image name replaces `CMD`; `--entrypoint` goes *before* the image name.

```
podman ps -a --filter ancestor=localhost/greeter:1.0
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
podman run --rm localhost/greeter:1.0 Harbor > /root/labs/05/override.json
cat /root/labs/05/override.json
podman run --rm --entrypoint id localhost/greeter:1.0 > /root/labs/05/id.txt
cat /root/labs/05/id.txt
podman run --rm localhost/greeter:1.0 id
podman ps -a --filter ancestor=localhost/greeter:1.0
```

</details>
