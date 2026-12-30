# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{pkgs, ...}: {
  imports = [./hardware-configuration.nix];

  # Use the systemd-boot EFI boot loader.
  boot = {
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;
    # https://wiki.cachyos.org/configuration/general_system_tweaks/#power-saving-tweaks
    kernelParams = [
      "rcutree.enable_rcu_lazy=1"
      "rcu_nocbs=all"
    ];

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  networking = {
    networkmanager.enable = true;
    wireless.enable = true; # Enables wireless support via wpa_supplicant.
    # proxy = {
    #   default = "http://user:password@proxy:port/";
    #   noProxy = "127.0.0.1,localhost,internal.domain";
    # };
  };

  services = {
    fwupd.enable = true;

    keyd = {
      enable = true;
      keyboards.internal = {
        ids = ["0001:0001:093d12dc"];

        # Mimic Apple Magic Keyboard's layout:
        # `Ctrl Alt Meta Space Meta Alt`
        settings.main = {
          leftmeta = "leftalt";
          leftalt = "leftmeta";
          rightalt = "rightmeta";
          rightcontrol = "rightalt";
        };
      };
    };

    # https://wiki.cachyos.org/configuration/general_system_tweaks/#power-saving-tweaks
    thermald.enable = true;
  };

  # Graphics
  hardware.nvidia = {
    # Whether to use open-source drivers
    open = false;

    # Enable NVIDIA modesetting for better power management and performance
    modesetting.enable = true;
    powerManagement.enable = true;

    # Configure PRIME offload
    prime = {
      offload.enable = true;
      # Use the correct Bus IDs for your system!
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
