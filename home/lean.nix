{ config, lib, pkgs, ... }:
{
  options.dotfiles.lean.enable = lib.mkEnableOption "Lean 4 and Neovim with lean.nvim" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.lean.enable {
    # Lake needs the Nix compiler to link against the same macOS SDK as Lean.
    home.packages = [
      (pkgs.symlinkJoin {
        name = "lean4-${pkgs.lean4.version}";
        paths = [ pkgs.lean4 ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram "$out/bin/lake" --set-default LEAN_CC "${pkgs.stdenv.cc}/bin/cc"
        '';
      })
    ];

    programs.neovim = {
      enable = true;
      vimAlias = false;
      viAlias = false;
      defaultEditor = false;
      plugins = [ pkgs.vimPlugins.lean-nvim ];
      initLua = ''
        vim.g.mapleader = " "
        vim.g.maplocalleader = " "
        -- Avoid EMFILE from the macOS file watcher in restricted sessions.
        vim.lsp.config("leanls", {
          capabilities = {
            workspace = { didChangeWatchedFiles = { dynamicRegistration = false } },
          },
        })
        require("lean").setup { mappings = true }
      '';
    };
  };
}
