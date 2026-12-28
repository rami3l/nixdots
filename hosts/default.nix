{
  pkgs,
  const,
  ...
}: let
  inherit (const) username;
in {
  nix.settings = {
    experimental-features = ["flakes" "nix-command"];
    trusted-users = ["root" "@wheel"];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "bak";
  };

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "C.UTF-8";
    LC_IDENTIFICATION = "C.UTF-8";
    LC_MEASUREMENT = "C.UTF-8";
    LC_MONETARY = "C.UTF-8";
    LC_NAME = "C.UTF-8";
    LC_NUMERIC = "C.UTF-8";
    LC_PAPER = "C.UTF-8";
    LC_TELEPHONE = "C.UTF-8";
    LC_TIME = "C.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "mac";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Gen Li";
    extraGroups = ["networkmanager" "wheel"];

    packages = with pkgs; [
      telegram-desktop
      zen-browser
    ];
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment = {
    systemPackages = with pkgs; [
      fastfetch
      git
      neovim

      ghostty
      libsecret
      loupe
      polkit_gnome
      ungoogled-chromium
      vlc
      wl-clipboard
      xdg-utils
      xwayland-satellite

      # Thumbnail support
      ffmpeg-headless
      ffmpegthumbnailer
      gdk-pixbuf
      libheif.bin
      libheif.out
      libjxl
      webp-pixbuf-loader
    ];
    pathsToLink = ["share/thumbnailers"];
  };

  # Desktop services and programs
  services = {
    automatic-timezoned.enable = true;
    gnome.gnome-keyring.enable = true;
    gvfs.enable = true;

    greetd = {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${pkgs.niri}/bin/niri-session";
      };
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    udisks2.enable = true;
  };

  programs = {
    fish.enable = true;

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        icu
      ];
    };

    niri.enable = true;
    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };

    dconf.enable = true;
    seahorse.enable = true;

    steam = {
      enable = true;
      extraCompatPackages = with pkgs; [proton-ge-bin];
    };
  };

  security = {
    polkit.enable = true;
    pam.services.greetd.enableGnomeKeyring = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      luciole
      xdg-desktop-portal-gtk
    ];
    config.common = {
      default = ["gtk"];
      "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
    };
  };
}
