{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
  # Replace the old hard-coded ~/.nix-profile hook. direnv loads lib/*.sh.
  home.file.".direnvrc".text = "# nix-direnv is loaded from ~/.config/direnv/lib/\n";
}
