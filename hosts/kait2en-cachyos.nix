{
  lib,
  inputs,
  pkgs,
  ...
}: let
  k = import ../pkgs/kait2en {
    inherit pkgs;
    inputs = {inherit (inputs) kait2en nix-cachyos-kernel;};
  };
in {
  hardware.kait2en = {
    kernelPackages = lib.mkDefault k.kernelPackages;
    modulePackages = lib.mkDefault (builtins.attrValues k.coreModules);
    wireless.package = lib.mkDefault k.wireless;
    thunderbolt.package = lib.mkDefault k.thunderbolt;
    i915.package = lib.mkDefault k.i915;
    gpuRuntimePm.package = lib.mkDefault k.gpuRuntimePm;
  };

  # Prevent CachyOS's older staging T2 drivers from competing with KaiT2en's
  # apple-t2-bridge stack.
  boot.blacklistedKernelModules = [
    "t2bce_core"
    "t2bce_dma"
    "t2bce_vhci"
    "t2bce_audio"
    "t2bce_ave"
  ];
}
