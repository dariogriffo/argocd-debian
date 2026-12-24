<div align="center">

# argocd

**The command-line client for Argo CD.**

![GitHub Release](https://img.shields.io/github/v/release/argoproj/argo-cd?display_name=tag)
![GitHub License](https://img.shields.io/github/license/argoproj/argo-cd)

</div>

## About

Argo CD is a declarative GitOps continuous delivery tool for Kubernetes: it
keeps the applications running in your clusters in sync with the manifests in
Git (plain YAML, Helm, Kustomize, Jsonnet or OCI). `argocd` is its official
command-line client.

Sign in with `argocd login <server>` (add `--sso` for single sign-on; it opens
a browser if `xdg-open` is available), then:

- `argocd app list`, `argocd app get <app>`, `argocd app diff <app>`
- `argocd app sync <app>`, `argocd app rollback <app>`, `argocd app wait <app>`
- `argocd appset`, `argocd proj`, `argocd repo`, `argocd cluster add <context>`

With `--core`, argocd talks to the Kubernetes API directly using your
kubeconfig, without an Argo CD API server.

**This package contains only the CLI.** The Argo CD server components run in
Kubernetes and are installed from upstream's manifests or Helm chart. Bash, zsh
and fish completions are included.

**[Read the documentation](https://argo-cd.readthedocs.io/)**
