{
  imports = [
    ./nix.nix
    ./packages.nix
    ./git.nix
    ./tmux.nix
    ./vim
    ./zsh.nix
    ./direnv.nix
    ./lean.nix
  ];

  home.stateVersion = "26.11";
}
