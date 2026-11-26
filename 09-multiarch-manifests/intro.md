# Multi-arch Manifests

The team has developers on Apple Silicon laptops (**arm64**) and servers on **amd64**. Both
should pull the *same* name, `harbor.example.com/agents/sandbox:1.0`, and each should get the
right binaries. A **manifest list** (OCI calls it an *image index*) makes that work. It is
a small document that points to one image per platform:

```
 hello09:1.0  (manifest list / OCI index, its own digest)
   ├── linux/amd64 ──► image manifest sha256:aaa... ──► layers for x86_64
   └── linux/arm64 ──► image manifest sha256:bbb... ──► layers for aarch64
```

Clients ask the registry for the list and then pull only the entry that matches their own platform.
UBI images are published this way: `skopeo inspect --raw` on `ubi10/ubi-micro` shows amd64,
arm64, ppc64le and s390x.

| Command | What it does |
|---------|--------------|
| `podman build --platform linux/amd64,linux/arm64 --manifest NAME .` | builds once per platform and adds each result to the list `NAME` |
| `podman manifest inspect NAME` | shows the list: one entry per platform, each with a digest |
| `podman manifest push --all NAME docker://REG/REPO:TAG` | pushes the list **and** every image it references |
| `skopeo inspect --raw docker://...` | reads the raw list from the registry |

To build for a CPU you don't have, `RUN` steps for the foreign platform run under **QEMU user
emulation**. The kernel hands foreign binaries to `qemu-*-static` through `binfmt_misc`. Setup
installed it for you. `COPY` and metadata steps need no emulation, so keep `RUN` steps for the
foreign platform few and small, or cross-compile in a native builder stage (Go makes this easy).

**Why it matters for Harbor and agent sandboxes:** Harbor stores manifest lists, scans every
platform in them and replicates them as a unit. When the agent sandbox is published as a list,
the same tag and the same signature work on a MacBook and on the server fleet.

Your files are in `/root/labs/09`. A local registry stands in for Harbor in this lab.
