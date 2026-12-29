{ config, inputs, lib, user, ... }:
let
  userInput = "path:${user.homeDirectory}/.config/dotfiles/user";
  defaultFlake = ''
    flake="$(dirname "$(readlink -f /etc/nix-darwin/flake.nix)")#macbook-pro"
    extraLockFlags+=(--override-input user-config ${lib.escapeShellArg userInput})
  '';
in
{
  imports = [ ../../darwin ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  system = {
    primaryUser = user.username;
    stateVersion = 6;
    configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  };
  users.users.${user.username}.home = user.homeDirectory;

  # Select the public configuration name only for the default flake.
  # Fail at build time if nix-darwin changes its default lookup.
  system.tools.darwin-rebuild.enable = false;
  environment.systemPackages = [
    (config.system.build.darwin-rebuild.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        substituteInPlace "$out/bin/darwin-rebuild" \
          --replace-fail 'flake="$(dirname "$(readlink -f /etc/nix-darwin/flake.nix)")"' \
                         ${lib.escapeShellArg defaultFlake}
      '';
    }))
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.${user.username} = import ../../home;
  };
}
