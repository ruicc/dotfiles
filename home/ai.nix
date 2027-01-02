{ pkgs, ... }:
{
  # Keep language toolchains in project devShells.
  home.packages = with pkgs; [
    codex gh ghq vim
    bat fd ripgrep jq tree unzip wget
  ];
}
