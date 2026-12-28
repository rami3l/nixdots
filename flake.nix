{
  description = "My personal Nix-based dotfiles";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    homebrew = {
      url = "github:koalalorenzo/home-manager-brew";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole.url = "github:noctalia-dev/luciole/cachix";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pacaptr-src = {
      url = "github:rami3l/pacaptr";
      flake = false;
    };
    rustup-src = {
      url = "github:rust-lang/rustup";
      flake = false;
    };
  };
  outputs = inputs:
    with inputs;
    let
      inherit (nixpkgs) lib;

      username = "rami3l";

      homes = {
        macos = {
          system = "aarch64-darwin";
          homeDirectory = "/Users/${username}";
        };
        linux = {
          system = "x86_64-linux";
          homeDirectory = "/home/${username}";
        };
      };

      customOverlay = final: prev: let
        system = prev.stdenv.hostPlatform.system;
      in {
        luciole = luciole.packages."${system}".default;
        zen-browser = zen-browser.packages."${system}".default;

        pacaptr-unstable = final.callPackage ./pkgs/pacaptr-unstable {inherit pacaptr-src;};
        rustup-unstable = final.callPackage ./pkgs/rustup-unstable {inherit rustup-src;};
      };

      mkConst = {
        home,
        isNixOS ? false,
      }: {
        inherit (home) homeDirectory;
        inherit username isNixOS;
      };

      commonImports = [./nixpkgs-config.nix];
      homeImports = [
        homebrew.homeManagerModules.default
        luciole.homeModules.default
        ./home.nix
      ];
    in {
      homeConfigurations =
        builtins.mapAttrs (
          _: home:
            home-manager.lib.homeManagerConfiguration {
              pkgs = nixpkgs.legacyPackages.${home.system}.extend customOverlay;
              modules = commonImports ++ homeImports;
              extraSpecialArgs = {const = mkConst {inherit home;};};
            }
        )
        homes;

      nixosConfigurations = let
        home = homes.linux;

        specialArgs = {
          const = mkConst {
            inherit home;
            isNixOS = true;
          };
        };
      in
        lib.genAttrs' [
          {
            hostName = "RaXPS15";
            imports = [nixos-hardware.nixosModules.dell-xps-15-9560];
          }
        ] (
          {
            hostName,
            imports ? [],
          }: let
            extras = {
              networking = {inherit hostName;};
              nixpkgs.overlays = [customOverlay];
              home-manager = {
                extraSpecialArgs = specialArgs;
                users.${username}.imports = homeImports;
              };
            };

            modules =
              imports
              ++ commonImports
              ++ [
                home-manager.nixosModules.home-manager
                ./hosts
                ./hosts/${hostName}
                extras
              ];
          in
            lib.nameValuePair hostName (lib.nixosSystem {
              inherit specialArgs modules;
              inherit (home) system;
            })
        );
    };
}
