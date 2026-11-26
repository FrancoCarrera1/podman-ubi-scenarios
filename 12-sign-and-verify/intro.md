# Sign and Verify Images

A digest proves *what* an image is. A **signature** proves *who* vouched for it. When the team
pulls an agent sandbox image, the runtime should refuse anything your CI did not sign, even
if someone with push rights uploads it to the right repository.

Podman and Skopeo speak **sigstore** natively. You don't need the `cosign` binary:

| Piece | File / flag | Role |
|-------|-------------|------|
| Key pair | `skopeo generate-sigstore-key` → `lab12.private` + `lab12.pub` | CI keeps the private key (passphrase-protected), everyone gets the public key |
| Where signatures live | `/etc/containers/registries.d/*.yaml` → `use-sigstore-attachments: true` | Signature is stored **in the registry** as tag `sha256-<digest>.sig`, same format as cosign |
| Signing | `podman push --sign-by-sigstore-private-key ... --sign-passphrase-file ...` | Signs the pushed manifest digest |
| Enforcement | `/etc/containers/policy.json` → `sigstoreSigned` + `keyPath` | Pull is **rejected** unless a valid signature exists |

```
CI:   podman push --sign-by-sigstore-private-key ──▶ registry: team/agent-sandbox:1.0
                                                        team/agent-sandbox:sha256-ab12….sig
Host: podman pull ─▶ policy.json: "localhost:9200" needs sigstoreSigned(lab12.pub)
                     ├─ :1.0           signature OK      ─▶ pulled
                     └─ :dev-unsigned  no signature      ─▶ REJECTED
```

| In this lab | In Harbor |
|-------------|-----------|
| `sha256-….sig` tag next to the image | Harbor recognises cosign/sigstore signatures and shows a **"signed"** check mark on the artifact |
| `policy.json` scoped to `localhost:9200` | Client-side enforcement; keep it, Harbor can't do this for you on every node |
| Rejecting an unsigned pull | Harbor project setting **"Cosign: prevent unsigned images from being pulled"** (content trust), enforced server-side |
| `lab12.private` + passphrase file | A CI secret; better, keyless signing (Fulcio/Rekor) or a KMS key |

Same commands work against <https://demo.goharbor.io>: push with
`--sign-by-sigstore-private-key` and the artifact shows as signed in the UI.

Your working directory is `/root/labs/12`. Setup created `keys/` (mode 700) and
`image/Containerfile` (takes `--build-arg VARIANT=...`), and saved the current
`policy.json` so the lab can put it back exactly.
