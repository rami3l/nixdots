{
  pkgs,
  lib,
  ...
}:
lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  homebrew.enable = false;

  programs = {
    ghostty.enable = true;
  };

  home.packages = with pkgs; [
    bitwarden-desktop
    evolutionWithPlugins

    # HACK: On macOS we still need to install quodlibet v4.7 from GitHub CI.
    # Switch to homebrew/nixpkgs once its available in any of these.
    quodlibet-full
  ];
}
