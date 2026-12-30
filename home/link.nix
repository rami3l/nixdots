{
  config,
  pkgs,
  lib,
  const,
  ...
}: let
  inherit (config.lib.file) mkOutOfStoreSymlink;
  inherit (pkgs) stdenv;
  inherit (lib) mergeAttrsList optionals;

  # NOTE: This is explicitly set to the absolute path of the base directory in
  # its string form; using paths will result in links to generated sources in
  # the Nix store, which will make the feedback loop much slower and prone to
  # GC-caused breakage.
  symlinkRoot = "${const.homeDirectory}/.config/nixdots/home/link";

  link = {
    files ? [],
    dirs ? [],
  }: let
    link = name: mkOutOfStoreSymlink "${symlinkRoot}/${name}";
    linkFile = name: {${name}.source = link name;};
    linkDir = name: {
      ${name} = {
        source = link name;
        recursive = true;
      };
    };
  in
    mergeAttrsList (map linkFile files ++ map linkDir dirs);
in {
  home.file = link {
    files = [
      ".ssh/config"
      ".gitignore"
      ".haskeline"
      ".proxychains/proxychains.conf"
    ];
  };

  xdg.configFile = link {
    files =
      [
        "fish/_config.fish"
        "fish/conf.d/nix.fish"
        "fish/functions/fish_hybrid_key_bindings.fish"
        "fish/functions/yy.fish"
        "ghostty/config"
        "jj/config.toml"
        "starship.toml"
      ]
      ++ optionals stdenv.hostPlatform.isLinux [
        "noctalia/config.toml"
      ]
      ++ optionals stdenv.hostPlatform.isDarwin [
        "ghostty/kitty.app.png"
        "karabiner/karabiner.json"
      ];
    dirs =
      [
        "bat"
        "ghostty/shaders"
        "git"
        "jjui"
        "zellij"
      ]
      ++ optionals stdenv.hostPlatform.isLinux [
        "fcitx5"
        "niri"
      ]
      ++ optionals stdenv.hostPlatform.isDarwin [
        "paneru"
      ];
  };
}
