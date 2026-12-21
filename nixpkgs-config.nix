{
  nixpkgs.config = {
    allowUnfree = true;

    # Shell
    # HACK: Actually, it seems to work great on darwin.
    # See: <https://github.com/NixOS/nixpkgs/blob/7a0f122f5090cf4c2ade2a13a0e229d4e19ba71f/pkgs/shells/fish/plugins/fzf-fish.nix#L69>
    problems.handlers."fzf.fish".broken = "warn";

    # Font
    input-fonts.acceptLicense = true;
  };
}
