{ config, pkgs, lib, inputs, ... }:
{
  # Kernels
  # The spec ones are from Lantian which is down due to security concern so we fetch it from chaotic.
  specialisation.cachyos.configuration = {
    #boot.kernelPackages =  
     boot.kernelPackages = pkgs.linuxPackages_cachyos-bore;
  };

  #boot.kernelPackages = pkgs.linuxPackages_cachyos-bore;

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

  # Default kernel: latest LTS (6.18). mkDefault so the specialisations above still override it.
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_6_18;

  # Mesa git integration.
  #chaotic.mesa-git.enable = true;

  # Bootloader: Limine (replaces systemd-boot).
  boot.loader.systemd-boot.enable = false;
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    maxGenerations = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;
}
