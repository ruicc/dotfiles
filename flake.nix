{
  description = "macOS configuration";

  inputs = {
    user-config = {
      url = "path:./defaults/user";
      flake = false;
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-nix.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";

    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ nix-darwin, home-manager, ... }:
    let
      local = builtins.fromJSON (builtins.readFile "${inputs.user-config}/user.json");
      user = if local ? username && local ? homeDirectory && local.username != "root"
        && builtins.match "[a-zA-Z0-9_][a-zA-Z0-9_.-]*" local.username != null
        && builtins.match "/.+" local.homeDirectory != null
        then local
        else throw "Missing or invalid user-config. Run make install as your login user.";
      mac = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs user; };
        modules = [
          ./hosts/macbook-pro
          home-manager.darwinModules.home-manager
        ];
      };
    in {
      darwinConfigurations.macbook-pro = mac;

      # Optional matched GHC/HLS pair for projects without their own shell.
      devShells.aarch64-darwin.haskell =
        let pkgs = inputs.nixpkgs.legacyPackages.aarch64-darwin;
        in pkgs.mkShellNoCC {
          packages = with pkgs; [ ghc cabal-install haskell-language-server ];
        };

      packages.aarch64-darwin.home = mac.config.home-manager.users.${user.username}.home.activationPackage;
      checks.aarch64-darwin.system = mac.system;
    };
}
