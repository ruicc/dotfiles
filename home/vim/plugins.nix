{ pkgs }:
with pkgs.vimPlugins; [
  coc-nvim
  editorconfig-vim
  fzf-vim
  vim-fugitive
  vim-gitgutter
  vim-rhubarb
  vim-surround
  vim-quickrun
  vim-nix
  vim-scala
  rust-vim
  agda-vim
  vim-terraform
  vim-better-whitespace
  (pkgs.vimUtils.buildVimPlugin {
    pname = "vim-smartword";
    version = "2015-04-25";
    src = pkgs.fetchzip {
      url = "https://codeload.github.com/kana/vim-smartword/tar.gz/608d4883bb1eff4131f44857a21119220e55886d";
      extension = "tar.gz";
      hash = "sha256-ZIozhd2cg7JlykG0izV3hWgPdc/Zix8JzXc152cZDxk=";
    };
  })
]
