![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/argocd-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/argocd-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/argocd-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/argocd-debian)

<h1>
   <p align="center">
     <a href="https://argo-cd.readthedocs.io/"><img src="https://github.com/dariogriffo/argocd-debian/blob/main/argocd-logo.svg" alt="Argo Logo" width="140" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/argocd-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Argo CD CLI for Debian
   </p>
</h1>
<p align="center">
 argocd is the command-line client for Argo CD, the declarative GitOps continuous delivery tool for Kubernetes.
</p>

# Argo CD CLI for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for the [Argo CD](https://github.com/argoproj/argo-cd/) command-line
client, `argocd`, hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- ppc64el (POWER, little endian) - All distributions
- s390x (IBM Z) - All distributions

Upstream publishes no i386, armel, armhf, riscv64 or loong64 Linux binaries, so
those architectures are not available.

> ℹ️ **Only the CLI.** The package installs `/usr/bin/argocd` with bash, zsh and
> fish completions. The Argo CD server components (API server, repo server,
> application controller...) run in Kubernetes from upstream's container images
> and are not part of this package.

`argocd` is a statically linked Go binary. Its only dependency is
`ca-certificates`, for TLS connections to the Argo CD API server and to
Kubernetes. `xdg-utils` is suggested so `argocd login --sso` can open your
browser.

Argo CD has no Debian or Ubuntu package. Ubuntu's `fish-common` ships an older
`argocd.fish` completion; this package's completion lives in fish's
`vendor_completions.d`, which takes precedence, so the two never collide.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Argo CD source code, see
[argo-cd](https://github.com/argoproj/argo-cd/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-argocd-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-argocd-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/argocd-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y argocd
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/argocd-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <argocd_version> <build_version> <architecture>
# Example: ./build.sh 3.6.7 1 arm64
```

### Build for all architectures
```sh
./build.sh <argocd_version> <build_version> all
# Example: ./build.sh 3.6.7 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, ppc64el, s390x)

## Disclaimer

- This repo is not open for issues related to Argo CD. This repo is only for _unofficial_ Debian packaging.
