{ config, pkgs, lib, ... }:
{
  # Tailscale : mesh VPN (WireGuard) pour relier ce PC à mon petit réseau.
  services.tailscale = {
    enable = true;

    # Ouvre UDP 41641 pour les connexions directes entre pairs (sans relais DERP).
    openFirewall = true;

    # "client" : rp_filter en mode lâche, requis pour le routage tailnet.
    # Passer à "both" si ce PC doit devenir exit node / routeur de sous-réseau.
    useRoutingFeatures = "client";

    # Permet à l'utilisateur wisp de piloter tailscaled sans sudo
    # (nécessaire pour la GUI trayscale).
    extraSetFlags = [ "--operator=wisp" ];
  };

  # Les pairs du tailnet atteignent les services de ce PC.
  # Le contrôle d'accès réel se fait dans les ACLs Tailscale.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # GUI : trayscale, wrapper GTK autour de la CLI tailscale.
  environment.systemPackages = [ pkgs.trayscale ];
}
