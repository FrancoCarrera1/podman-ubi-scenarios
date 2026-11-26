# Done: Sign and Verify Images

You can now:

- Generate a passphrase-protected sigstore key pair with `skopeo generate-sigstore-key`
- Store signatures in the registry (`use-sigstore-attachments` in `registries.d`)
- Sign at push time with `podman push --sign-by-sigstore-private-key --sign-passphrase-file`
- Enforce signatures for **one** registry scope in `policy.json` without changing the default
- Read a rejection: *"A signature was required, but no signature exists"*

## Why it matters for Harbor / agent sandboxes

| You did | With Harbor |
|---------|-------------|
| `sha256-<digest>.sig` attachment | Harbor lists the signature as an accessory of the artifact and shows it as **signed**; `cosign` and Podman signatures are interchangeable |
| `policy.json` → `sigstoreSigned` for `localhost:9200` | Same entry for `harbor.example.com/team` on every host that runs agent sandboxes: they refuse unsigned images even if Harbor is misconfigured |
| Unsigned pull rejected locally | Turn on the project's **content trust** ("prevent unsigned images from being pulled") so Harbor refuses too |
| Signed what you pushed | Sign **after** the Trivy scan passes, so a signature means "built by CI and scanned" |
| Key + passphrase files | Store them as CI secrets; consider keyless signing (Fulcio + Rekor) or a KMS-backed key |

Try a signed push to a project on <https://demo.goharbor.io> and look for the signature icon.

## Cheat-sheet

```bash
skopeo generate-sigstore-key --output-prefix KEY --passphrase-file PASSFILE
cat /etc/containers/registries.d/x.yaml   # docker: { HOST:PORT: { use-sigstore-attachments: true } }
podman push --sign-by-sigstore-private-key KEY.private --sign-passphrase-file PASSFILE IMAGE
skopeo copy --sign-by-sigstore-private-key KEY.private --sign-passphrase-file PASSFILE SRC DST
jq '.transports.docker["HOST:PORT/ns"] = [{"type":"sigstoreSigned","keyPath":"/etc/pki/containers/KEY.pub"}]' \
  /etc/containers/policy.json
podman image trust show
```
