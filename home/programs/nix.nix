{
  pkgs,
  const,
  ...
}: {
  programs.nh = {
    enable = true;
    flake = const.nixdotsDirectory;
  };

  home.packages = with pkgs; [
    alejandra
    deadnix
    nixd
    statix
  ];
}
