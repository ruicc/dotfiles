{ pkgs, ... }:
{
  home.packages = with pkgs; [
    direnv
    gh
    ghq
    hello
    mtr
    unixtools.watch
  ];
}
