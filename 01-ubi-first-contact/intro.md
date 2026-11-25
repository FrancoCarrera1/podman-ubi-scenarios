# First Contact with UBI

Red Hat's **Universal Base Images (UBI)** are RHEL-based container images that anyone can
pull, use, and **redistribute for free**, with no Red Hat subscription. They come with a
free package repository (a subset of RHEL BaseOS and AppStream), so `dnf install` works
inside them on any host, including this Ubuntu VM.

Everything in this course is built on UBI 10 from `registry.access.redhat.com`.

| Image | Package manager | Use it for |
|-------|-----------------|------------|
| `ubi10/ubi` | `dnf` | General purpose, build stages, when you need lots of packages |
| `ubi10/ubi-minimal` | `microdnf` | Smaller runtime images that still need to install packages |
| `ubi10/ubi-micro` | none | Smallest runtime; you copy finished binaries in |
| `ubi10/ubi-init` | `dnf` | Runs **systemd** as PID 1 for multi-service containers |

Red Hat also publishes ready-made runtime images on the same registry
(`ubi10/httpd-24`, `ubi10/nodejs-22`, `ubi10/go-toolset`, ...), which later scenarios use.

## Always use fully qualified names

`podman pull ubi10/ubi` makes Podman *guess* which registry you meant (a "short name"),
which is a supply-chain risk. In this course you always write the full name:

```
registry.access.redhat.com/ubi10/ubi:latest
└──────── registry ──────┘└ repo ─┘└ tag ┘
```

Your working directory is `/root/labs/01`.
