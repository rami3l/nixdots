# nixdots

## Quick Start

Clone this repo (note that the target directory is hardcoded and is not subject
to change):

```console
> git clone https://github.com/rami3l/nixdots ~/.config/nixdots
```

### NixOS + Home Manager

NixOS profiles are named after the hostname of the machine, which then import
the corresponding Home Manager profile. To apply the configuration, run:

```console
> sudo nixos-rebuild switch --flake ".#$(hostname)"
```

#### Kait2en on MacBookPro16,1

You need to get a copy of `firmware.tar` as described in [this
document][`FIRMWARE.md`] as the "method 2".

[`FIRMWARE.md`]: https://github.com/kaiT2en/KaiT2en-NixOS/blob/6170869b25c1e98d688a65822ff62b5e89c6e7bb/nix/FIRMWARE.md

To install the drivers to disk, run:

```console
> sudo mkdir -p /lib/firmware/brcm
> sudo tar -xf firmware.tar -C /lib/firmware/brcm
```

The above step is required both inside and after the NixOS installer.

Additionally, inside the installer, the following steps are also required to
reload the wireless drivers without restarting:

```console
> sudo modprobe -r brcmfmac_wcc
> sudo modprobe -r brcmfmac
> sudo modprobe brcmfmac
> sudo modprobe -r hci_bcm4377
> sudo modprobe hci_bcm4377
```

### Home Manager Only

Run the following command to bootstrap the build (replace `<profile>` with the
actual profile name such as `macos` or `linux`):

```console
> nix run home-manager -- switch --flake .#<profile>
```

Afterwards, you can apply the configuration like so:

```console
> home-manager switch --flake .#<profile>
```

#### Enable GPU Acceleration

With `targets.genericLinux.enable = true`, [there should be a warning][warning]
when doing the `switch` if the graphics libraries are not configured correctly.
To fix this, simply run the suggested command.

[warning]: https://home-manager.dev/manual/unstable/usage/gpu-non-nixos.html#when-sudo-is-available-fixing-the-host-os
