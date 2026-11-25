# Authoring scenarios

Every scenario is a Killercoda scenario directory **and** runs locally through `labctl`,
and in CI through `tests/run.sh`. Copy `01-ubi-first-contact` as the reference.

## Layout

```
NN-slug/
  index.json        Killercoda manifest (backend.imageid is always "ubuntu")
  intro.md          concept primer: why this matters, a small table or diagram, the lab dir
  setup.sh          background setup: bootstrap block + scenario fixtures + lab_ready
  foreground.sh     copied from _common/ by tools/sync-common.sh (never edit per scenario)
  stepN.md          task, then <details> Hint, then <details> Solution (exact format below)
  stepN-verify.sh   exit 0 = pass; print ONE helpful line on failure
  finish.md         recap, command cheat-sheet, "Why it matters for Harbor / agent sandboxes"
  reset.sh          local-only cleanup (labctl reset, tests): remove ONLY what this scenario created
tests/solutions/NN-slug/stepN.sh   the exact solution, run by CI
```

Register every scenario in `structure.json` (`{"path": "NN-slug", "title": "NN - Title"}`).

## Rules

- **Images:** UBI 10 from `registry.access.redhat.com/ubi10/...`, always fully qualified.
  Exceptions only where UBI has no equivalent (`docker.io/library/registry:2`).
  Build your own tooling images from UBI where possible (e.g. squid comes from the UBI repo).
- **Runs as root** (Killercoda's user is root). Lab dir: `/root/labs/NN`. Rootless tasks
  use the `student` user that the scenario's `setup.sh` creates.
- **Portability:** must work on Ubuntu 24.04 with its podman 4.9 (Killercoda + CI) **and**
  Fedora/RHEL podman 5/6 (local). Avoid features newer than podman 4.9 (no Quadlet `.pod`
  or `.build` files, no `podman generate systemd`, no `--secret ...,type=env` surprises: test it).
- **setup.sh** starts with `#!/bin/bash`, `set -uo pipefail`, then the two marker lines
  `# >>> bootstrap` / `# <<< bootstrap` (filled in by `tools/sync-common.sh`), then
  fixtures, pre-pulls via `lab_pull IMAGE...` (images the learner is not meant to pull
  themselves), and finally `lab_ready`.
- **Unique names across the curriculum** (containers, pods, networks, volumes, images,
  users other than `student`), because local tests share one podman store.
  Scenario NN may only publish host ports `8000+NN*100` .. `8000+NN*100+99`
  (scenario 05 → 8500-8599; scenario 10 → 9000-9099).
- **reset.sh** must never run `podman system reset`, `rm -a`, `rmi -a`, or touch other
  scenarios' resources. Delete the shared UBI base images only in 01.
- **Verify scripts** check *outcomes* (state of images, containers, files, HTTP responses),
  not the exact commands typed. Accept any correct approach. Must fail before the solution
  runs (tests/run.sh warns otherwise). Use `podman ... --format` / `jq`, not fragile grep.
- **Solutions** are idempotent-enough to run once on a fresh setup, non-interactive
  (`podman login --password-stdin`, `-y`, no editors: use heredocs).
- **Solution format** in stepN.md (checked by `tools/check.py` against tests/solutions):

  ````
  <details><summary>Solution</summary>

  ```bash
  ...identical to tests/solutions/NN-slug/stepN.sh minus the shebang and set -euo pipefail...
  ```

  </details>
  ````

- Killercoda extras are welcome in hints: append `{{exec}}` after a closing code fence
  to make it clickable (labctl strips it). Do not put `{{exec}}` in Solution blocks.
- `skopeo inspect` always with `--no-tags` (the tag listing is flaky and slow).

## Test

```bash
python3 tools/check.py && tools/sync-common.sh --check
sudo tests/run.sh NN            # inside a Linux VM, e.g. `podman machine ssh`
```
