{
  pkgs,
  lib,
  ...
}: let
  inherit (lib) optionals;
in {
  home.packages = with pkgs;
    [
      cargo-audit
      cargo-binstall
      cargo-bloat
      cargo-flamegraph
      cargo-nextest
      cargo-release
      cargo-sweep
      cargo-watch
      cmake
      # cargo-valgrind
      kache
      rust-bindgen
      rustup-unstable
    ]
    ++ optionals stdenv.hostPlatform.isLinux [
      clang
    ];
}
