{
  description = "macOS and NixOS configurations";

  inputs = {
    user-config = {
      url = "path:./defaults/user";
      flake = false;
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-nix.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # Pin the latest stable Homebrew separately from nix-homebrew's default.
    homebrew-brew = {
      url = "github:Homebrew/brew/7.0.25";
      flake = false;
    };
    home-manager.url = "github:nix-community/home-manager/release-26.11";

    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.inputs.brew-src.follows = "homebrew-brew";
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
      homebrewModule = {
        imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ./darwin/homebrew.nix ];
        # nix-homebrew normally reads the version from its own flake.lock.
        # Match the homebrew-brew input tag above when overriding its source.
        nix-homebrew.package = inputs.homebrew-brew // rec {
          version = "7.0.25";
          name = "brew-${version}";
        };
      };
      # Base system for any Apple Silicon Mac. Machine flakes add their own modules.
      mkDarwin =
        { username
        , homeDirectory ? "/Users/${username}"
        , modules ? [ ]
        , homeModules ? [ ]
        , specialArgs ? { }
        }:
        nix-darwin.lib.darwinSystem {
          inherit specialArgs;
          modules = [
            home-manager.darwinModules.home-manager
            ./darwin/common.nix
            ({ lib, ... }: {
              # Keep this flake's nixpkgs even if another module sets its own.
              nixpkgs.source = lib.mkForce inputs.nixpkgs;
              nixpkgs.flake.source = lib.mkForce inputs.nixpkgs;
              nixpkgs.hostPlatform = "aarch64-darwin";
              system.primaryUser = username;
              users.users.${username}.home = homeDirectory;
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "before-home-manager";
                users.${username}.imports = [ ./home ] ++ homeModules;
              };
            })
          ] ++ modules;
        };
      aiVm = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          home-manager.nixosModules.home-manager
          ./hosts/ai-vm
        ];
      };
      mac = mkDarwin {
        inherit (user) username homeDirectory;
        specialArgs = { inherit inputs user; };
        modules = [ homebrewModule ./hosts/macbook-pro ];
      };
    in {
      lib = { inherit mkDarwin; };
      darwinModules = {
        default = ./darwin/common.nix;
        homebrew = homebrewModule;
      };
      homeModules.default = ./home;

      darwinConfigurations.macbook-pro = mac;
      nixosConfigurations.ai-vm = aiVm;
      checks.x86_64-linux.ai-vm = aiVm.config.system.build.toplevel;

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
