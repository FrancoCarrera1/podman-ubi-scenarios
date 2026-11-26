# Build Cache and Context

Every `podman build` starts by sending the **build context** (the directory you
pass, usually `.`) to the builder. Anything in that directory can end up in the image through a
`COPY . .` line. That includes `.env` files with tokens, the whole `.git` history and
local junk. The **`.containerignore`** file (Podman also reads `.dockerignore`) lists what
must never leave your workstation.

The builder then runs the instructions in order and **caches each step as a layer**. A step is
reused only if it is identical to before *and* every step above it was reused. So put the
slow steps that rarely change (installing dependencies) **above** the fast steps that change on every commit (copying
your source).

```
 good order                          bad order
 FROM python-312-minimal   cached    FROM python-312-minimal   cached
 COPY requirements.txt .   cached    COPY . .                  CHANGED (you edited app.py)
 RUN pip install ...       cached    RUN pip install ...       re-runs, downloads again
 COPY . .                  CHANGED   CMD ...
 CMD ...
```

| Tool | What it does |
|------|--------------|
| `.containerignore` | excludes paths from the build context (same syntax as `.gitignore`) |
| `ARG NAME=default` + `--build-arg NAME=value` | build-time variables, for example the release version |
| `LABEL org.opencontainers.image.version=...` | metadata that registries like Harbor show and filter on |
| `podman history IMAGE` | the layers of an image and the instruction that created each one |

**Why it matters for Harbor and agent sandboxes:** an image you push is public to everyone who
can pull from that project, and its layers keep every file forever (deleting it in a later layer
does not help). A leaked `.env` in an agent sandbox image means a leaked API key. Good layer
order makes CI rebuilds take seconds and lets Harbor and clients reuse layers they already have.

The app lives in `/root/labs/06/app`. It is a small Flask service that someone wrote without
paying attention to the context or the cache. Look at it before you start:

```
ls -la /root/labs/06/app
```
