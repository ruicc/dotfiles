{ pkgs }:
# Wrap the pinned binary, not nixpkgs' original Vim.
pkgs.vimUtils.makeCustomizable (pkgs.vim.overrideAttrs (final: _: {
  version = "9.2.1617";
  src = pkgs.fetchFromGitHub {
    owner = "vim";
    repo = "vim";
    rev = "v${final.version}";
    hash = "sha256-FzxxV3NYmGqQvAAHfrvnRpC3COAXzJUmZD7f+QGllu0=";
  };
}))
