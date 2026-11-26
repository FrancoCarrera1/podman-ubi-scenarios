# Container Lifecycle

In scenario 01 every container lived for one command and was gone (`--rm`). Real workloads,
including an AI agent sandbox, are **long-running**: they start detached, write logs, get
inspected while running, get restarted when they crash, and are removed cleanly at the end.

```
             podman run = create + start
 podman create ──► Created ──► podman start ──► Running ──► podman stop ──► Exited
                                                 ▲   │                        │
                                 podman restart ─┘   └─ process ends ──────────┤
                                                                              │
                         podman start (same container, same filesystem) ◄─────┘
 podman rm  : delete a stopped container (add -f to stop it first)
```

| Command | What it does |
|---------|--------------|
| `podman run -d --name NAME ...` | start in the background, with a name you choose |
| `podman logs [-f] [--tail N] [--since 30s] NAME` | read what PID 1 wrote to stdout/stderr |
| `podman exec [-it] NAME CMD` | run an extra process *inside* the running container |
| `podman cp SRC NAME:DST` / `podman cp NAME:SRC DST` | copy files in or out |
| `podman stop` / `start` / `restart` | change the state, keep the container |
| `--restart=always` / `--restart=on-failure:N` | let Podman restart it for you |
| `podman ps -a --format '{{.Names}} {{.Status}}'` | list containers your way (Go templates) |

The container's writable layer lives exactly as long as the container. `stop`/`start` keeps
it, `rm` throws it away. Keep that in mind for scenario 04 (volumes).

Your working directory is `/root/labs/02`.
