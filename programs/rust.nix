{pkgs, ...}: {
  home.packages = with pkgs; [
    cargo-audit
    cargo-binstall
    cargo-bloat
    cargo-flamegraph
    cargo-nextest
    cargo-release
    cargo-sweep
    cargo-watch
    clang
    cmake
    # cargo-valgrind
    kache
    rust-bindgen
    rustup-unstable
  ];
}
