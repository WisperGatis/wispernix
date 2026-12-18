{ config, pkgs, lib, inputs, ... }:
{
  # Kernels
  # CachyOS BORE kernel from nix-cachyos-kernel, so it is substituted from the
  # binary cache. The chaotic overlay's linuxPackages_cachyos-bore was compiled
  # from source because chaotic's cache is disabled (see flake/modules.nix).
  specialisation.cachyos.configuration = {
     boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;
  };

  #boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;

  # Zen kernel, picked from the Limine menu.
  specialisation.zen.configuration = {
    boot.kernelPackages = pkgs.linuxPackages_zen;
  };

  # CachyOS EAC-compatible kernel (experimental, from nix-cachyos-kernel).
  # Needs Secure Boot, TPM 2.0, IOMMU and kernel lockdown to be trusted by EAC.
  # Selectable from the Limine menu; the default entry stays unaffected.
  specialisation.cachyos-eac.configuration = {
    boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-eac;
  };

  # Adding a lts just in case.
  # boot.kernelPackages = pkgs.linuxPackages_6_6;

  # Mesa git integration.
  #chaotic.mesa-git.enable = true;

  # Bootloader: Limine (replaces systemd-boot).
  boot.loader.systemd-boot.enable = false;
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    maxGenerations = 10;
    style = {
      # Artwork PNG (see assets/limine/wallpaper.png); swap the file to change it.
      wallpapers = [ ../assets/limine/wallpaper.png ];
      # Keep the artwork's proportions instead of stretching it to the screen.
      wallpaperStyle = "centered";
      # Fills the area around the centered image; matches the bottom edge of the artwork.
      backdrop = "A1A195";
    };
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;
}
