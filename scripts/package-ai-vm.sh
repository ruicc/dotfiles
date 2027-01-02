#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export COPYFILE_DISABLE=1
# Only the guest inputs, never local secrets or the Mac user's home.
tar -czf "$tmp/guest.tar.gz" flake.nix flake.lock defaults/user/user.json \
  hosts/ai-vm/default.nix nixos/hyperv.nix \
  home/{common,ai,nix,git,tmux,zsh,direnv}.nix config/gitconfig config/tmux/tmux.conf \
  config/zsh/{zprofile,zshrc,fzf.zsh,prompt.zsh} scripts/{git-identity,install-ai-vm}.sh
cp scripts/windows/create-ai-vm.ps1 hosts/ai-vm/README.md "$tmp/"
(cd "$tmp" && zip -q ai-vm.zip README.md guest.tar.gz create-ai-vm.ps1)
mv "$tmp/ai-vm.zip" result-ai-vm.zip
