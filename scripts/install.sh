#!/bin/bash
# Run as the owner of /etc/nix-darwin. Only darwin-rebuild needs sudo.
set -euo pipefail
repo=$(pwd -P)
cfg=/etc/nix-darwin
[[ $(id -un) == ruicc && $(uname -m) == arm64 && $HOME == /Users/ruicc ]] || {
  echo "ruicc の Apple Silicon Mac 用の初回設定です。" >&2; exit 1;
}
[[ -w "$cfg" && -f "$repo/flake.nix" && -f "$repo/flake.lock" ]] || exit 1
if [[ -L "$cfg/flake.nix" && $(readlink "$cfg/flake.nix") == "$repo/flake.nix" ]]; then
  exec make switch
fi
for name in flake.nix flake.lock; do
  [[ -f "$cfg/$name" && ! -L "$cfg/$name" ]] || {
    echo "既存の $cfg/$name を確認してください。" >&2; exit 1;
  }
done
make preview
make switch
backup=$(mktemp -d "$cfg/before-dotfiles.XXXXXXXX")
echo "元の設定を $backup に保存します。"
for name in flake.lock flake.nix; do
  cp -p "$cfg/$name" "$backup/$name"
  ln -s "$repo/$name" "$backup/link-$name"
done
for name in flake.lock flake.nix; do
  mv -f "$backup/link-$name" "$cfg/$name"
done
echo "次回から make switch または sudo darwin-rebuild switch を使えます。"
