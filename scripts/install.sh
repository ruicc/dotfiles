#!/bin/bash
# Run as the owner of /etc/nix-darwin. Only darwin-rebuild needs sudo.
set -euo pipefail
repo=$(pwd -P)
cfg=/etc/nix-darwin
if (( EUID == 0 )); then
  echo "make install は sudo を付けずに通常ユーザーで実行してください。" >&2
  exit 1
fi
# uname -m reports x86_64 under Rosetta even on Apple Silicon.
if ! /usr/bin/arch -arm64 /usr/bin/true; then
  echo "arm64 の実行に失敗しました。Apple Silicon Mac が必要です。" >&2
  exit 1
fi
for name in flake.nix flake.lock; do
  [[ -f "$repo/$name" ]] || { echo "$repo/$name がありません。" >&2; exit 1; }
done
if [[ -L "$cfg/flake.nix" && $(readlink "$cfg/flake.nix") == "$repo/flake.nix" ]]; then
  exec make switch
fi
[[ -w "$cfg" ]] || { echo "$cfg の書き込み権限がありません。" >&2; exit 1; }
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
