# Keep secrets out of the build context

The app directory contains a `.env` file with an (fake) API token and a `.git` directory.
The current `Containerfile` does `COPY . .`, so **both end up in the image**.

1. Optional: see the leak yourself. Build the app as it is and list
   `/opt/app-root/src` inside the image.
2. Create `/root/labs/06/app/.containerignore` so that `.env` and `.git` (and other
   things that don't belong in an image) are left out of the build context.
3. Build the image as **`localhost/app06:ctx`**. `app.py` must still be in
   `/opt/app-root/src`. `.env` and `.git` must not.

Don't change the `Containerfile` yet: that comes in the next step.

<details><summary>Hint</summary>

The image runs `python app.py` by default, so override the entrypoint to look inside:

```
cd /root/labs/06/app
podman build -t localhost/app06:leaky .
podman run --rm --entrypoint ls localhost/app06:leaky -A /opt/app-root/src
```{{exec}}

`.containerignore` takes one pattern per line, like `.gitignore`: `.git`, `.env`, `*.env`, ...
Ignoring the `Containerfile` itself is common too: the build reads it anyway.

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/06/app
# 1. See the leak: build as-is and list what landed in the image
podman build -q -t localhost/app06:leaky .
podman run --rm --entrypoint ls localhost/app06:leaky -A /opt/app-root/src
podman rmi localhost/app06:leaky
# 2. Exclude secrets, VCS data and build files from the context
cat > .containerignore <<'IGN'
.git
.env
*.env
__pycache__/
*.pyc
Containerfile
.containerignore
IGN
podman build -t localhost/app06:ctx .
podman run --rm --entrypoint ls localhost/app06:ctx -A /opt/app-root/src
```

</details>
