{ config, pkgs, lib, inputs, ... }:
{
  # user(s)? 
  users.users.wisp = {
    isNormalUser = true;
    description = "wisp";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "libvirtd"
      "docker"
      # Obscura : le service autorise les commandes des membres du groupe.
      # Déclaratif pour ne plus perdre l'accès à chaque rebuild.
      "obscura"
    ];

    packages = with pkgs; [
      kdePackages.kate
      thunderbird
    ];
  };
}
