{
  description = "My personal Nix-based dotfiles";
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
    kait2en.url = "github:kaiT2en/KaiT2en-NixOS";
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
  outputs = {
    nixpkgs,
    home-manager,
    nixos-hardware,
    homebrew,
    kait2en,
    zen-browser,
    pacaptr-src,
    rustup-src,
    ...
  }
  : let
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

    customOverlay = final: prev: {
      zen-browser = zen-browser.packages."${prev.stdenv.hostPlatform.system}".default;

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
      inherit (nixpkgs) lib;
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
        # {
        #   hostName = "RaMBP16i";
        #   imports = [kait2en];
        # }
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
      )
      // {
        # Temporary NixOS installation image for the MBP 16,1.
        RaMBP16Installer = lib.nixosSystem {
          inherit (home) system;

          modules = [
            ({
              modulesPath,
              pkgs,
              ...
            }: {
              imports = [
                (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")

                kait2en.nixosProfiles.macbookpro16-1
              ];

              networking.networkmanager.enable = true;

              nix.settings = {
                experimental-features = ["nix-command" "flakes"];
                extra-substituters = ["https://nix.channings.me"];
                extra-trusted-public-keys = ["garage:JZet/fsItH8cJ6SKLci1+BuMIQGDfZSa/8GxGpKcxss="];
              };

              environment.systemPackages = with pkgs; [
                git
                vim
                usbutils
                dosfstools
                btrfs-progs
                cryptsetup
              ];
            })
          ];
        };
      };
  };
}
