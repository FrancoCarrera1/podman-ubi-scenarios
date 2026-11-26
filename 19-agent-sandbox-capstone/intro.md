# Capstone: Ship an Agent Sandbox

This scenario builds the setup the team will actually run: **one long-lived agent
container per developer**, inside a dedicated Podman VM. Claude Code or Codex works in
it with only the project mounted, no valuable credentials, and one way out: the doorman
with the guest list. You'll go from Containerfile to a running, verified service.

```
 you / CI                                   this VM  (the team's Podman VM)
┌──────────────┐  podman push + sigstore  ┌────────────────────────────┐
│ Containerfile│ ───────────────────────▶ │ capstone-harbor-standin    │ localhost:9900
└──────────────┘     signature            │ (real life: Harbor)        │
                                          └─────────────┬──────────────┘
                     pull BY DIGEST; policy.json demands │ the signature
 systemd + Quadlet  /etc/containers/systemd/            ▼
┌───────────────────────────────────────────────────────────────────────────────┐
│  capstone-agent ──[capstone-internal: Internal=true]──▶ capstone-proxy ──[capstone-egress]──▶ allow-listed APIs
│  read-only, no caps, user agent, /workspace volume       squid allow-list
└───────────────────────────────────────────────────────────────────────────────┘
```

| Step | You do | Real-world equivalent |
|------|--------|-----------------------|
| 1 | Containerfile: UBI 10 minimal + Node.js + git, non-root `agent` | the team's image repo |
| 2 | push, sign with a sigstore key, make `policy.json` require it | CI robot account + Harbor signature enforcement |
| 3 | Quadlet units: two networks, proxy, agent pinned by digest | what runs in every developer's sandbox |
| 4 | collect the evidence | what you show the security review |

**Already prepared by setup** (so you can focus on the agent):

- `capstone-harbor-standin`: a `registry:2` on `localhost:9900`, plain HTTP for this one
  registry (`/etc/containers/registries.conf.d/99-capstone-harbor-standin.conf`).
  Scenario 10 covers TLS and authentication.
- Someone already pushed an **unsigned** `localhost:9900/sandbox/agent-sandbox:latest`.
  Leave it there: it's your imposter.
- `localhost/capstone/egress-proxy:1.0`: scenario 18's squid doorman, built from
  `/root/labs/19/proxy/` with the guest list in `/root/labs/19/proxy/allowlist/`.
- `/etc/containers/policy.json` was backed up. `labctl reset 19` puts it back.

Your working directory is `/root/labs/19`.
