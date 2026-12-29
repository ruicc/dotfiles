{ pkgs, ... }:
{
  # CVE-2026-160591: require Vim >= 9.2.1608.
  home.packages = [
    (pkgs.vim.overrideAttrs (final: _: {
      version = "9.2.1617";
      src = pkgs.fetchFromGitHub {
        owner = "vim";
        repo = "vim";
        rev = "v${final.version}";
        hash = "sha256-FzxxV3NYmGqQvAAHfrvnRpC3COAXzJUmZD7f+QGllu0=";
      };
    }))
  ];

  home.file = {
    ".vimrc".source = ../config/vim/vimrc;
    ".vim/autoload/plug.vim".source = "${pkgs.vimPlugins.vim-plug}/plug.vim";
    ".tmp/.gitkeep".text = "";
  } // builtins.listToAttrs (map (name: {
    name = ".vim/${name}";
    value = {
      source = ../config/vim + "/${name}";
      recursive = true;
    };
  }) [ "colors" "dictionary" "ftplugin" "plugin" "coc_config.vim" "coc-settings.json" ]);
}
