{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/default.nix
  ];

  # Pas de documentation des paquets (python3.14-doc fait échouer le rebuild et prend de la place).
  documentation.doc.enable = false;

  system.stateVersion = "26.05";
}
