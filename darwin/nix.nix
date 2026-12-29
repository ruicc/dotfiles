{ inputs, config, ... }:
let
  version = "2.36.1+1";
  packages = inputs.nixpkgs-nix.legacyPackages.${config.nixpkgs.hostPlatform.system};
in {
  nix = {
    enable = true;
    package = packages.nixVersions.nix_2_36;
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      # nix-darwin already adds cache.nixos.org and its signing key.
      # https://github.com/input-output-hk/haskell.nix/blob/master/docs/tutorials/getting-started.md
      substituters = [ "https://cache.iog.io" ];
      trusted-public-keys = [
        "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ="
      ];
    };
  };
  assertions = [{
    assertion = config.nix.package.version == version;
    message = "Expected Nix ${version}, found ${config.nix.package.version}. Review darwin/nix.nix and flake.lock.";
  }];
}
