# Opt-in via flake.nix's darwinModules.homebrew (includes nix-homebrew).
{ config, lib, ... }:
{
  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
    autoMigrate = false;
    enableRosetta = false;
    # Use the Homebrew API for official packages and declare other taps in Nix.
    mutableTaps = false;
    taps = { };
  };

  # The Nix-managed Homebrew repository has no Git tags to describe.
  # Supply the pinned package version through Homebrew's own env-file loader.
  environment.etc."homebrew/brew.env".text = ''
    HOMEBREW_VERSION=${config.nix-homebrew.package.version}
  '';

  homebrew = {
    enable = true;
    taps = builtins.attrNames config.nix-homebrew.taps;
    global.autoUpdate = false;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # Stop the switch instead of removing anything not listed here.
      cleanup = lib.mkDefault "check";
    };
    casks = lib.mkDefault [
      "iterm2"
      "macvim-app"
    ];
  };
}
