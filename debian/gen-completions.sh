#!/bin/sh
# Generate argocd's shell completions into a package root.
#
# Usage: gen-completions.sh <argocd-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream generates them with cobra.
set -eu

ARGOCD=$1
ROOT=$2

# Keep any config or cache writes out of the builder's home.
FAKE_HOME=$(mktemp -d)
trap 'rm -rf "$FAKE_HOME"' EXIT
run() {
    HOME="$FAKE_HOME" XDG_CONFIG_HOME="$FAKE_HOME/.config" XDG_CACHE_HOME="$FAKE_HOME/.cache" "$ARGOCD" "$@"
}

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
# vendor_completions.d, not /usr/share/fish/completions: Ubuntu's fish-common
# ships its own argocd.fish there, and vendor completions take precedence.
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

run completion bash > "$BASH_DIR/argocd"
run completion zsh > "$ZSH_DIR/_argocd"
run completion fish > "$FISH_DIR/argocd.fish"

# Fail loudly if cobra's output format changes.
grep -q '__start_argocd argocd' "$BASH_DIR/argocd"
grep -q '^#compdef argocd' "$ZSH_DIR/_argocd"
grep -q '^complete -c argocd ' "$FISH_DIR/argocd.fish"

chmod 644 "$BASH_DIR/argocd" "$ZSH_DIR/_argocd" "$FISH_DIR/argocd.fish"
