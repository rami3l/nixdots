{
  pkgs,
  lib,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  homebrew.enable = false;

  programs = {
    luciole = {
      enable = true;
      settings.browser = {
        view_mode = "miller";
        show_hidden = true;
      };
    };

    ghostty.enable = true;
  };

  home.packages = with pkgs; [
    bitwarden-desktop
    evolutionWithPlugins

    # HACK: On macOS we still need to install quodlibet v4.7 from GitHub CI.
    # Switch to homebrew/nixpkgs once its available in any of these.
    quodlibet-full
  ];

  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };
  };
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
}
