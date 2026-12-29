{ pkgs, lib, ... }:
let
  source = ../../config/vim;
in
{
  programs.vim = {
    enable = true;
    packageConfigurable = import ./package.nix { inherit pkgs; };
    plugins = lib.mkForce (import ./plugins.nix { inherit pkgs; });
    extraConfig = "source ~/.vimrc";
  };

  home.packages = with pkgs; [
    ripgrep fd bat nodejs
    nixd nixfmt
    typescript typescript-language-server prettier
    bash-language-server shfmt
    pyright ruff
    rust-analyzer rustfmt metals scalafmt fourmolu
    vscode-langservers-extracted yaml-language-server
  ];

  home.file = {
    ".vimrc".source = source + "/vimrc";
    ".vim/coc-settings.json".source = source + "/coc-settings.json";
  } // lib.genAttrs [ ".vim/conf" ".vim/colors" ".vim/dictionary" ".vim/after" ".vim/plugin" ]
    (name: {
      source = source + "/${lib.removePrefix ".vim/" name}";
      recursive = true;
    });
}
