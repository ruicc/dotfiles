{ pkgs, ... }:
{
  home.packages = with pkgs; [
    direnv
    fzf
    gh
    ghq
    hello
    mtr
    unixtools.watch
  ];
}
