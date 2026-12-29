{ pkgs, ... }:
{
  home.packages = with pkgs; [
    fzf
    gh
    ghq
    hello
    mtr
    unixtools.watch
  ];
}
