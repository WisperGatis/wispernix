{ config, pkgs, lib, inputs, ... }:
{
  programs.steam = {
    enable = true;
    # Millennium now comes from nixpkgs (upstream removed its own flake).
    # Previously: extraArgs = "-system-composer -cef-disable-gpu-compositing";
    # re-add via an override if steamWithMillennium supports it.
    package = pkgs.steamWithMillennium;
  };
}
