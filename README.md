# Podman + UBI Scenarios

19 hands-on, auto-graded scenarios for learning **Podman** with Red Hat's free
**Universal Base Images (UBI 10)**. The course runs in the browser on
[Killercoda](https://killercoda.com/) or on any Linux box you own, and every scenario is
tested in CI on a fresh Ubuntu 24.04 VM.

The course builds toward one goal: **build, sign and ship container images to a Harbor
registry**, finishing with a hardened sandbox image for running AI coding agents.

Everything is free: UBI images and their package repos need no Red Hat subscription,
Killercoda is free, and Harbor is open source.

## Curriculum

### A. Foundations

| # | Scenario | Skills |
|---|----------|--------|
| 01 | [First Contact with UBI](01-ubi-first-contact) | UBI variants, fully qualified names, `skopeo inspect`, `--rm` |
| 02 | [Container Lifecycle](02-container-lifecycle) | detached runs, logs, exec, `podman cp`, restart policies |
| 03 | [Ports, Env and Inspect](03-ports-env-inspect) | `ubi10/httpd-24`, `-p`, `-e`/`--env-file`, `inspect --format` |
| 04 | [Volumes and Mounts](04-volumes-and-mounts) | named volumes, bind mounts `:Z` / `:ro`, volume export/import |

### B. Building images

| # | Scenario | Skills |
|---|----------|--------|
| 05 | [Containerfile Basics](05-containerfile-basics) | `microdnf`, OCI labels, non-root `USER`, ENTRYPOINT vs CMD |
| 06 | [Build Cache and Context](06-build-cache-and-context) | `.containerignore` (keep secrets out), layer ordering, `ARG`, history |
| 07 | [Multi-stage Builds to ubi-micro](07-multistage-to-micro) | `go-toolset` → `ubi-micro`, 30x smaller images, OCI archives |
| 08 | [Scripted Builds with Buildah](08-buildah-scripted) | `buildah from/run/config/commit/mount`, `--squash` |
| 09 | [Multi-arch Manifests](09-multiarch-manifests) | amd64 + arm64 in one manifest list, `manifest push --all` |

### C. Shipping (Harbor prep)

| # | Scenario | Skills |
|---|----------|--------|
| 10 | [Private Registry with TLS and Auth](10-private-registry-auth) | own CA, `certs.d` trust, htpasswd, `podman login`, auth.json |
| 11 | [Tags, Digests and Skopeo](11-tags-digests-skopeo) | tag strategy, pin by digest, mirror base images, delete tags |
| 12 | [Sign and Verify Images](12-sign-and-verify) | sigstore keys, signed push, `policy.json` enforcement |

### D. Running

| # | Scenario | Skills |
|---|----------|--------|
| 13 | [Pods and Networks](13-pods-and-networks) | DNS on user networks, `--internal` networks, pods + sidecars |
| 14 | [Rootless Podman and User Namespaces](14-rootless-userns) | subuid maps, `podman unshare`, `--userns=keep-id` |
| 15 | [Quadlet Services](15-quadlet-services) | `.container` / `.network` units, `systemctl --user`, linger |
| 16 | [Kube YAML with podman kube play](16-kube-play) | `kube generate/play/down`, ConfigMaps, PVCs, fix broken YAML |

### E. Agent sandbox

| # | Scenario | Skills |
|---|----------|--------|
| 17 | [Hardened Container Runtime](17-hardened-runtime) | read-only rootfs, `--cap-drop=ALL`, no-new-privileges, limits, `--network none` |
| 18 | [Egress Allow-list Proxy](18-egress-allowlist-proxy) | squid built from UBI, internal + egress networks, domain allow-list |
| 19 | [Capstone: Ship an Agent Sandbox](19-agent-sandbox-capstone) | build, sign and push the agent image, run it by digest with Quadlet behind the proxy, then prove it |

How the capstone fits together:

```
build (05-09) ──> push + sign to registry (10-12) ──> run hardened (13-18)
                                                       │
  Podman VM ───────────────────────────────────────────┘
   ├─ sandbox-internal network (no internet)
   │    └─ agent-sandbox  (non-root, read-only, no caps, image pinned by signed digest)
   └─ egress-proxy (dual-homed) ──> only api.anthropic.com, api.openai.com, registry.npmjs.org, ...
```

## Ways to run it

### 1. In the browser (Killercoda, free)

Killercoda builds scenarios straight from a GitHub repo, the same way
[ckad-killercoda-scenarios](https://github.com/FrancoCarrera1/ckad-killercoda-scenarios)
works:

1. Sign in at [killercoda.com/creator](https://killercoda.com/creator).
2. Under **Repository**, connect `FrancoCarrera1/podman-ubi-scenarios` and add the deploy
   key and webhook it shows you.
3. Push to `main`. The scenarios appear under your Killercoda profile.

Each scenario runs on a fresh Ubuntu 24.04 VM as root. A background script installs
Podman, Skopeo and Buildah while you read the intro.

### 2. On your own Linux box (`labctl`)

Any Linux box with Podman works, such as a Podman machine on your Mac, your RHCE Vagrant
VMs, or Fedora, RHEL, Alma or Ubuntu:

```bash
git clone https://github.com/FrancoCarrera1/podman-ubi-scenarios && cd podman-ubi-scenarios
sudo ./labctl list
sudo ./labctl start 05        # setup + intro
sudo ./labctl step 05 1       # task (solution hidden)
sudo ./labctl check 05 1      # grade it
sudo ./labctl solution 05 1   # stuck? reveal it
sudo ./labctl reset 05        # remove what the scenario created
```

On a Mac, run it inside the Podman VM: `podman machine ssh`, then `cd` to the repo
(your home folder is shared into the VM by default). Tip: create a **separate** machine
for the labs so they don't clutter your everyday one:
`podman machine init labs --memory 8192 && podman machine ssh labs`.

### 3. Other free, interactive resources

- [Red Hat interactive labs](https://lab.redhat.com): includes a free,
  short "Deploying containers using Podman" lab on real RHEL. It's a good way to check the
  RHEL-specific parts (SELinux `:Z`, `container-tools`).
- [iximiuz Labs Podman playground](https://labs.iximiuz.com/playgrounds/podman): a
  throwaway Linux box with Podman for free-form experiments.
- [demo.goharbor.io](https://demo.goharbor.io): a public Harbor demo instance (wiped
  regularly). Rerun the scenario 10-12 commands against a real Harbor: projects, robot
  accounts, signatures, and Trivy scans.

## Troubleshooting

**`Fatal glibc error: CPU does not support x86-64-v3`**: UBI 10, like RHEL 10, is compiled for
x86-64-v3, so it needs AVX2. Some Killercoda hosts, and VMs with a generic CPU type
(`qemu64`/`x86-64-v2`, or VMware EVC below Haswell), don't have it. Every scenario's setup
detects this and turns on a **UBI 9 fallback**: a `registries.conf.d` rewrite that serves each
`registry.access.redhat.com/ubi10/*` name from the matching `ubi9/*` image. A yellow note in the
terminal tells you. The commands stay the same, output says RHEL 9, and the checks accept both.
The rewrite itself is the `prefix`/`location` feature of
[registries.conf](https://github.com/containers/image/blob/main/docs/containers-registries.conf.5.md),
the same feature you'd use to point a team at a Harbor proxy cache.

On your own VM, the better fix is giving it the host CPU type (`-cpu host`, "host-passthrough",
or Proxmox CPU type `host`). To try the fallback anywhere, run `sudo LAB_FORCE_UBI9=1 ./labctl start NN`.
CI runs every scenario both ways.

## How it's tested

The [scenarios workflow](.github/workflows/scenarios.yml) lints every scenario. It checks
the manifest, that the solutions match the markdown, and that the shared setup code is in
sync, and runs `shellcheck`. Then it runs each scenario on its own fresh `ubuntu-24.04`
runner, the same base Killercoda uses:

```
setup.sh -> for each step: verify must FAIL -> run solution -> verify must PASS -> reset
```

To run one yourself: `sudo tests/run.sh 12`. To write a new scenario, see
[AUTHORING.md](AUTHORING.md).

## License

[Unlicense](LICENSE) (public domain).
