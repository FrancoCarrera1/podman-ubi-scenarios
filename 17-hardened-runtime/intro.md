# Hardened Container Runtime

An AI coding agent runs commands that it chose itself, sometimes because of text it read
in a README, an issue or a web page. Plan for the day it gets **hijacked** by a prompt
injection: the container has to limit what a hostile process can do, even though that
process is running "your" agent.

Podman's defaults are reasonable, but they're tuned for running ordinary services. An
agent sandbox needs much tighter settings. Each flag below closes one specific door:

| Flag | Without it, a hijacked agent could... | With it |
|------|----------------------------------------|---------|
| `--read-only` | plant a backdoor in `/usr/bin`, edit `/etc/profile.d`, tamper with its own tools | the image's filesystem is immutable |
| `--tmpfs /tmp` | (needed scratch space) | writable RAM disk, wiped on every restart |
| `-v VOL:/workspace` | (needs somewhere to work) | the **only** persistent writable path: the code you meant it to edit |
| `--user 1000:1000` | act as root inside: own every file, and land as root after a runtime escape | ordinary unprivileged UID |
| `--cap-drop=ALL` | use Podman's 11 default capabilities: `CHOWN`, `DAC_OVERRIDE` (ignore file permissions), `SETUID`, `NET_BIND_SERVICE`, ... | an empty capability bounding set |
| `--security-opt no-new-privileges` | run a setuid binary (`su`, `sudo`, file-capability tools) to get privileges back | `execve` can never grant more privileges |
| `--pids-limit` | fork-bomb the VM and take down every developer's agent | process count is capped by a cgroup |
| `--memory` / `--cpus` | start a runaway build or a crypto-miner that starves the host | memory and CPU are capped by cgroups |
| `--network none` | exfiltrate your source code and tokens to anywhere | no interfaces except `lo` |

```
            hijacked agent process
                     │
   ┌─────────────────▼──────────────────┐
   │ uid 1000, CapBnd=0, NoNewPrivs=1   │  identity + privileges   (step 2)
   │ / read-only, /tmp tmpfs, /workspace│  filesystem              (step 1)
   │ pids.max, memory.max, cpu.max      │  cgroup limits           (step 3)
   │ network: none  (or proxy only)     │  egress                  (step 4, scenario 18)
   └────────────────────────────────────┘
```

You can't change these flags on a running container. To tighten it, you **recreate** it,
which is why the team will define the sandbox once, in a Quadlet file (scenario 19).

The image is `registry.access.redhat.com/ubi10/ubi-minimal` (already pulled).
Your working directory is `/root/labs/17`.
