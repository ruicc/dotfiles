#!/bin/bash
# Keep the user's identity outside the repository and Nix store.
set -eu
src="$HOME/.gitconfig"
dst="$HOME/.gitconfig.local"
if [[ -f "$src" && ! -L "$src" && ! -e "$dst" && ! -L "$dst" ]]; then
  umask 077
  tmp=$(mktemp "$HOME/.gitconfig.local.XXXXXXXX")
  trap 'rm -f "$tmp"' EXIT
  for key in user.name user.email; do
    if value=$(git config --no-includes --file "$src" --get "$key"); then
      git config --file "$tmp" "$key" "$value"
    fi
  done
  if [[ -s "$tmp" ]]; then ln "$tmp" "$dst"; fi
fi
