# Order layers for cache hits

With the current `Containerfile`, every edit to `app.py` changes the `COPY . .` layer. Every
step after it then runs again, so `pip install` downloads Flask on every build.

1. Rewrite `/root/labs/06/app/Containerfile` so dependencies are installed **before** the
   source code is copied: copy only `requirements.txt`, run `pip install`, *then* `COPY . .`.
2. Build it as **`localhost/app06:a`**.
3. Make a source-only change: edit the `GREETING` string in `app.py`.
4. Build again as **`localhost/app06:b`**. The output should show `Using cache` for the
   `pip install` step, and the build should take about a second.

The check compares the layers of `:a` and `:b`: they must share the dependency layer and
differ only in the source layer.

<details><summary>Hint</summary>

Time the two builds to feel the difference:

```
cd /root/labs/06/app
time podman build -t localhost/app06:a .
```{{exec}}

Compare layer digests side by side:

```
diff <(podman image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' localhost/app06:a) \
     <(podman image inspect --format '{{range .RootFS.Layers}}{{println .}}{{end}}' localhost/app06:b)
```{{exec}}

</details>

<details><summary>Solution</summary>

```bash
cd /root/labs/06/app
cat > Containerfile <<'CF'
FROM registry.access.redhat.com/ubi10/python-312-minimal
# Dependencies first: this layer is rebuilt only when requirements.txt changes
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
# Source last: it changes on every commit
COPY . .
EXPOSE 8080
CMD ["python", "app.py"]
CF
podman build -t localhost/app06:a .
# A source-only change...
sed -i 's/hello from app06/hello again from app06/' app.py
# ...rebuilds only the last COPY: watch for "Using cache" on the pip step
podman build -t localhost/app06:b .
podman image inspect --format '{{len .RootFS.Layers}} layers' localhost/app06:a localhost/app06:b
```

</details>
