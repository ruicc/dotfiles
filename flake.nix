{
  description = "macOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-nix.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";

    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ nix-darwin, home-manager, ... }:
    let
      mac = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/macbook-pro
          home-manager.darwinModules.home-manager
        ];
      };
    in {
      darwinConfigurations.macbook-pro = mac;
      packages.aarch64-darwin.home = mac.config.home-manager.users.ruicc.home.activationPackage;
      checks.aarch64-darwin.system = mac.system;
    };
}
