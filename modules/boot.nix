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
    # Signs the Limine EFI binary with sbctl keys.
    # Before rebuilding, create and enroll keys:
    #   sudo sbctl create-keys
    #   sudo sbctl enroll-keys --microsoft
    # and put the firmware in Setup Mode if needed.
    # Note: this signs Limine only, not kernels.
    secureBoot.enable = true;
  };
  # Provides the sbctl CLI for key management.
  environment.systemPackages = [ pkgs.sbctl ];
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;
}
