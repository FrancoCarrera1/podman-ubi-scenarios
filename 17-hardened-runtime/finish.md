# Done: Hardened Runtime

You layered five independent defences on one container and checked each one from the
inside, which is where it counts:

| Layer | Flags | Evidence inside |
|-------|-------|-----------------|
| Filesystem | `--read-only --tmpfs /tmp -v VOL:/workspace` | writes to `/usr/bin` fail |
| Identity | `--user 1000:1000` (+ `:U` on the volume) | `Uid: 1000` |
| Privileges | `--cap-drop=ALL --security-opt no-new-privileges` | `CapBnd: 0000000000000000`, `NoNewPrivs: 1` |
| Resources | `--pids-limit --memory --cpus` | `/sys/fs/cgroup/{pids,memory,cpu}.max` |
| Network | `--network none` | only `lo` in `/sys/class/net` |

**Why it matters for agent sandboxes:** none of these flags trusts the agent. A prompt
injection can make the agent *want* to plant a backdoor, read a root-only file or
fork-bomb the VM. These flags make sure it *can't*. On RHEL and Fedora, SELinux adds
another layer on top (`container_t`, per-container MCS labels). On Ubuntu, AppArmor does
the same job. Scenario 18 replaces `--network none` with an allow-list proxy, and the
capstone (19) writes the same settings into a Quadlet file: `ReadOnly=true`,
`DropCapability=ALL`, `NoNewPrivileges=true`, `User=`, `Tmpfs=`, `Volume=`.

```bash
podman run -d --name sandbox \
  --read-only --tmpfs /tmp:rw,size=64m,mode=1777 -v work:/workspace:U \
  --user 1000:1000 --cap-drop=ALL --security-opt no-new-privileges \
  --pids-limit 128 --memory 512m --cpus 1 --network none \
  registry.access.redhat.com/ubi10/ubi-minimal sleep infinity
podman exec sandbox grep -E '^(Uid|CapEff|CapBnd|NoNewPrivs)' /proc/self/status
podman inspect sandbox --format '{{.HostConfig.ReadonlyRootfs}} {{.EffectiveCaps}} {{.HostConfig.NetworkMode}}'
podman stats --no-stream sandbox
```
