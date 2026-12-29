{ config, inputs, ... }:
{
  imports = [ ../../darwin ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  system = {
    primaryUser = "ruicc";
    stateVersion = 6;
    configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  };
  users.users.ruicc.home = "/Users/ruicc";

  # Select the public configuration name only for the default flake.
  # Fail at build time if nix-darwin changes its default lookup.
  system.tools.darwin-rebuild.enable = false;
  environment.systemPackages = [
    (config.system.build.darwin-rebuild.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        substituteInPlace "$out/bin/darwin-rebuild" \
          --replace-fail 'flake="$(dirname "$(readlink -f /etc/nix-darwin/flake.nix)")"' \
                         'flake="$(dirname "$(readlink -f /etc/nix-darwin/flake.nix)")#macbook-pro"'
      '';
    }))
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.ruicc = import ../../home;
  };
}
