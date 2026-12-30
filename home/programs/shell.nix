{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs) stdenv;
  inherit (lib) optionals;
in {
  programs.fish = {
    enable = true;
    shellInit = "source (status dirname)/_config.fish";
    plugins = let
      mkPlugin = name: {
        inherit name;
        inherit (pkgs.fishPlugins.${name}) src;
      };
    in
      map mkPlugin ["bass" "done" "fzf-fish"];
  };

  home.packages = with pkgs;
    [
      starship

      ast-grep
      bandwhich
      bat
      curl
      dust
      entr
      eza
      fd
      ffmpeg
      fzf
      ghostscript
      glow
      htop
      hyperfine
      imagemagick
      jq
      mdbook
      mtr
      nmap
      onefetch
      ouch
      pacaptr-unstable
      parallel
      resvg
      ripgrep
      rlwrap
      shellcheck
      smartmontools
      tlrc
      tokei
      trash-cli
      typst
      # valgrind
      websocat
      wget
      xh
      yazi
      yt-dlp
      zellij
    ]
    ++ optionals stdenv.hostPlatform.isLinux [
      unzip
      wl-clipboard
    ]
    ++ optionals stdenv.hostPlatform.isDarwin [
      coreutils-prefixed
      duti
      iproute2mac
      macism
      mas
      terminal-notifier
    ];
}
