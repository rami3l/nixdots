{
  description = "My personal Nix-based dotfiles";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
      "https://cache.lantian.pub/lantian"
      "https://nix.channings.me"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "garage:JZet/fsItH8cJ6SKLci1+BuMIQGDfZSa/8GxGpKcxss="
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
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    homebrew = {
      url = "github:koalalorenzo/home-manager-brew";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kait2en = {
      url = "github:kaiT2en/KaiT2en-NixOS";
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
  outputs = inputs: let
    inherit (inputs.nixpkgs) lib;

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
      luciole = inputs.luciole.packages.${system}.default;
      zen-browser = inputs.zen-browser.packages.${system}.default;

      pacaptr-unstable = final.callPackage ./pkgs/pacaptr-unstable {inherit (inputs) pacaptr-src;};
      rustup-unstable = final.callPackage ./pkgs/rustup-unstable {inherit (inputs) rustup-src;};
    };

    mkSpecialArgs = {
      home,
      isNixOS ? false,
    }: {
      inherit inputs;
      const = {
        inherit (home) homeDirectory;
        inherit username isNixOS;
      };
    };

    commonImports = [./nixpkgs-config.nix];
    homeImports = [
      inputs.homebrew.homeManagerModules.default
      inputs.luciole.homeModules.default
      ./home
    ];
  in {
    homeConfigurations =
      builtins.mapAttrs (
        _: home:
          inputs.home-manager.lib.homeManagerConfiguration {
            pkgs = inputs.nixpkgs.legacyPackages.${home.system}.extend customOverlay;
            modules = commonImports ++ homeImports;
            extraSpecialArgs = mkSpecialArgs {inherit home;};
          }
      )
      homes;

    nixosConfigurations = let
      home = homes.linux;
      specialArgs = mkSpecialArgs {
        inherit home;
        isNixOS = true;
      };
    in
      builtins.mapAttrs (
        hostName: {
          imports ? [],
        }: let
          extras = {
            networking = {inherit hostName;};
            nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned customOverlay];
            home-manager = {
              extraSpecialArgs = specialArgs;
              users.${username}.imports = homeImports;
            };
          };

          modules =
            imports
            ++ commonImports
            ++ [
              inputs.home-manager.nixosModules.home-manager
              ./hosts
              ./hosts/${hostName}
              extras
            ];
        in
          lib.nixosSystem {
            inherit specialArgs modules;
            inherit (home) system;
          }
      )
      {
        RaXPS15 = {imports = [inputs.nixos-hardware.nixosModules.dell-xps-15-9560];};
        # RaMBP16i = {imports = [kait2en];};
      }
      // {
        # Temporary NixOS installation image for the MBP 16,1.
        RaMBP16Installer = lib.nixosSystem {
          inherit specialArgs;
          inherit (home) system;

          modules = [
            ({
              modulesPath,
              pkgs,
              ...
            }: {
              imports = [
                {nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];}
                (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
                inputs.kait2en.nixosProfiles.macbookpro16-1
                ./hosts/kait2en-cachyos.nix
              ];

              # The minimal installer enables ZFS when available, but we don't care about it here.
              boot.supportedFilesystems.zfs = lib.mkForce false;

              networking.networkmanager.enable = true;

              nix.settings = {
                experimental-features = ["nix-command" "flakes"];
                extra-substituters = [
                  "https://nix-community.cachix.org"
                  "https://noctalia.cachix.org"
                  "https://cache.lantian.pub/lantian"
                  "https://nix.channings.me"
                ];
                extra-trusted-public-keys = [
                  "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
                  "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
                  "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
                  "garage:JZet/fsItH8cJ6SKLci1+BuMIQGDfZSa/8GxGpKcxss="
                ];
              };

              environment.systemPackages = with pkgs; [
                git
                vim
                usbutils
                dosfstools
                btrfs-progs
                cryptsetup
              ];

              # No need to install the hybrid GPU control application
              # in the temporary installation environment.
              # The actual GPU runtime-PM kernel module stays enabled.
              hardware.kait2en.gpuControl.mode = lib.mkForce null;
            })
          ];
        };
      };
  };
}
