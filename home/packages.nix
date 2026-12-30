{ pkgs, ... }:
{
  home.packages = with pkgs; [
    cachix
    devenv
    direnv
    gh
    ghq
    git-filter-repo
    hello
    htop
    mtr
    nix-prefetch-git
    nkf
    unixtools.watch
    wget
    yq
    zip
  ];
}
