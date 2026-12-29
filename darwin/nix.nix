{ inputs, config, ... }:
let
  version = "2.36.1+1";
  packages = inputs.nixpkgs-nix.legacyPackages.${config.nixpkgs.hostPlatform.system};
in {
  nix = {
    enable = true;
    package = packages.nixVersions.nix_2_36;
    settings.experimental-features = [ "nix-command" "flakes" ];
  };
  assertions = [{
    assertion = config.nix.package.version == version;
    message = "Expected Nix ${version}, found ${config.nix.package.version}. Review darwin/nix.nix and flake.lock.";
  }];
}
