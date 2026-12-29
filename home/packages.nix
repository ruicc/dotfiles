{ pkgs, ... }:
{
  home.packages = with pkgs; [
    fzf
    ghq
    hello
    mtr
    unixtools.watch
  ];
}
