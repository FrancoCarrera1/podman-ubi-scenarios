# Multi-stage Builds to ubi-micro

Building software needs a lot of tools: compilers, headers, package caches. Running it usually needs
almost none of them. A **multi-stage build** keeps the two apart in one `Containerfile`. One
stage compiles, and the final stage starts from a small base and copies in **only the result**.

```
 Stage "builder"                                   Final image
 ubi10/go-toolset  (~1 GB, Go + gcc + git)         ubi10/ubi-micro  (~25 MB, no package manager)
 ┌──────────────────────────────┐                  ┌──────────────────────────────┐
 │ /opt/app-root/src/main.go    │                  │                              │
 │ go build ──► hello07 (static)│── COPY --from ──►│ /usr/local/bin/hello07       │
 └──────────────────────────────┘    builder       │ USER 1001                    │
   thrown away after the build                     └──────────────────────────────┘
```

| Builder fact | Why you care |
|--------------|--------------|
| `go-toolset` runs as **uid 1001**, workdir **`/opt/app-root/src`** | `COPY --from=builder /opt/app-root/src/...`; don't `RUN` as root out of habit |
| `CGO_ENABLED=0` | gives a static binary with no libc dependency, so it runs on micro (or even `scratch`) |
| `ubi-micro` has no `dnf`/`microdnf` | the runtime can't install packages, so an attacker can't install anything either |

**Why it matters for Harbor and agent sandboxes:** each package you don't ship is a CVE that
Harbor's scanner never reports and an attacker never uses. Small images also push and pull
faster across the fleet. The agent sandbox follows the same pattern: tools are built in a fat
stage, and only what the agent needs goes into a small, non-root runtime.

The source (`main.go`, `go.mod`, standard library only) is in `/root/labs/07`.
