{
  imports = [
    ./nix.nix
    ./packages.nix
    ./git.nix
    ./tmux.nix
    ./vim.nix
    ./zsh.nix
    ./direnv.nix
  ];
  home.stateVersion = "26.11";
}
