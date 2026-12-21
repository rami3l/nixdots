{pkgs, ...}: {
  programs.uv.enable = true;

  home.packages = [
    pkgs.python3
  ];
}
