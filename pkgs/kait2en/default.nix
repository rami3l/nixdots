# Based on <https://github.com/h0cheung/nix-packages/blob/b268fcf7d34a7492e8bf160fd9173f141298a52a/pkgs/kait2en/default.nix>.
{
  pkgs,
  inputs,
}: let
  onlyDrvs = attrs: pkgs.lib.filterAttrs (_: pkgs.lib.isDerivation) attrs;

  # Use nix-cachyos-kernel's pinned build so the kernel + .dev hit https://cache.lantian.pub/lantian
  # directly (avoiding ~50m kernel compilation in CI and saving private cache bandwidth).
  # CachyOS 7.3+ already includes the Asahi/T2 SPI-HID declarations (HID_TYPE_SPI_KEYBOARD,
  # HID_TYPE_SPI_MOUSE, HID_SPI_DEVICE) in include/linux/hid.h AND CONFIG_VIDEO_VIM2M=m in its
  # defconfig, so no extra kernel patches are required.
  kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;
  kernel = kernelPackages.kernel;

  # Ensure out-of-tree and runtime-patched modules use the kernel's Clang/LLVM toolchain & flags
  # (LLVM=1, LLVM_IAS=1, CC=clang, LD=ld.lld, etc.) when building against the ThinLTO kernel.
  # Strip ${kernel.dev} prefixes from __FILE__/WARN_ON/BUG_ON strings so uncompressed .ko files
  # don't retain runtime references to kernel.dev / clang-wrapper / LLVM.
  # Single space-free flag so Nix makeFlags word-splitting never breaks GNU make.
  kernelMakeFlags = (kernel.commonMakeFlags or []) ++ ["KCFLAGS=-ffile-prefix-map=${kernel.dev}/="];
  kernelPkgs = pkgs // {stdenv = kernel.stdenv;};
  callWithKernelStdenv = pkgs.lib.callPackageWith (
    kernelPkgs // {callPackage = pkgs.lib.callPackageWith kernelPkgs;}
  );
  withKernelMakeFlags = drv:
    drv.overrideAttrs (
      old:
        {
          disallowedReferences = (old.disallowedReferences or []) ++ [kernel.dev];
          makeFlags = (old.makeFlags or []) ++ kernelMakeFlags;
        }
        // pkgs.lib.optionalAttrs (old ? buildPhase && builtins.isString old.buildPhase) {
          buildPhase =
            builtins.replaceStrings
            [''make -j"$NIX_BUILD_CORES"'']
            [''make -j"$NIX_BUILD_CORES" ${pkgs.lib.escapeShellArgs kernelMakeFlags}'']
            old.buildPhase;
        }
    );

  # All out-of-tree T2 kernel modules (apple-t2-bridge, t2smc, t2bdrm, t2gmux, t2touchbar, etc.)
  coreModules = pkgs.lib.mapAttrs (_: drv: withKernelMakeFlags drv) (
    onlyDrvs (callWithKernelStdenv "${inputs.kait2en}/modules" {inherit kernel;})
  );

  # CachyOS kernels expose an unpacked patched directory as `kernel.src` (via applyPatches),
  # whereas KaiT2en's runtime-patched modules assume a tarball and invoke `tar -xf "$src"`.
  fixDirSrcUnpack = paths: drv:
    withKernelMakeFlags (
      drv.overrideAttrs (old: {
        unpackPhase = ''
          runHook preUnpack
          if [ -d "$src" ]; then
            for rel in ${pkgs.lib.escapeShellArgs paths}; do
              mkdir -p "$(dirname "$rel")"
              cp -a "$src/$rel" "$rel"
            done
            chmod -R u+w .
          else
            ${old.unpackPhase}
          fi
          runHook postUnpack
        '';
      })
    );

  # Runtime-patched in-tree modules used by MacBookPro16,1 / T2 profiles
  wireless =
    fixDirSrcUnpack [
      "drivers/net/wireless/broadcom/brcm80211/brcmfmac"
      "drivers/net/wireless/broadcom/brcm80211/brcmutil"
      "drivers/net/wireless/broadcom/brcm80211/include"
      "drivers/bluetooth"
    ] (
      callWithKernelStdenv "${inputs.kait2en}/nix/pkgs/wireless" {inherit kernel;}
    );
  thunderbolt = fixDirSrcUnpack ["drivers/thunderbolt"] (
    callWithKernelStdenv "${inputs.kait2en}/nix/pkgs/thunderbolt" {inherit kernel;}
  );
  i915 =
    fixDirSrcUnpack [
      "drivers/gpu/drm"
      "drivers/platform/x86/intel_ips.h"
    ] (
      callWithKernelStdenv "${inputs.kait2en}/nix/pkgs/i915" {inherit kernel;}
    );
  gpuRuntimePm = fixDirSrcUnpack ["drivers/gpu/drm/amd"] (
    callWithKernelStdenv "${inputs.kait2en}/nix/pkgs/gpu-runtime-pm" {inherit kernel;}
  );
  apfs = kernelPackages.apfs;

  allModules = coreModules // {inherit wireless thunderbolt i915 gpuRuntimePm apfs;};

  # Aggregate derivation so CI builds and caches every individual module in one target
  kernelModulesBundle = pkgs.symlinkJoin {
    name = "kait2en-kernel-modules-${kernel.version}";
    paths = builtins.attrValues allModules;
  };

  # Userspace T2 apps, services, and audio DSP stack (ALSA UCM2 + PipeWire filter chains).
  # Exclude `t2-dgpu-control` since MBP 16,1 doesn't use it.
  allApps = onlyDrvs (pkgs.callPackage "${inputs.kait2en}/apps" {});
  apps = removeAttrs allApps ["t2-dgpu-control"];
  ucmConf = pkgs.callPackage "${inputs.kait2en}/nix/pkgs/t2bce_audio-alsa-ucm-conf" {};

  appsBundle = pkgs.symlinkJoin {
    name = "kait2en-apps";
    paths = (builtins.attrValues apps) ++ [ucmConf];
  };
in {
  inherit
    kernel
    kernelPackages
    coreModules
    wireless
    thunderbolt
    i915
    gpuRuntimePm
    apfs
    allModules
    kernelModulesBundle
    apps
    ucmConf
    appsBundle
    ;
}
