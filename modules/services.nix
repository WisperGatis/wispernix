{ config, pkgs, lib, inputs, ... }:
{
  services.flatpak.enable = true;

  services.printing.enable = true;

  #Needed for hyprfm
  services.gvfs.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = false;
    ports = [ 22 ];
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PubkeyAuthentication = true;
      AuthenticationMethods = "publickey";

      AllowUsers = [ "wisp" ];

      MaxAuthTries = 3;
      MaxSessions = 2;
      LoginGraceTime = 30;

      ClientAliveInterval = 60;
      ClientAliveCountMax = 3;
      
      DisableForwarding = true;
    };
  };
  # Firewall sloprules.
  networking.firewall = {
    enable = true;

    extraInputRules = ''
      ip saddr 172.22.22.59 tcp dport 22 accept
    '';
  };
  
  networking.nftables.enable = true;
}
