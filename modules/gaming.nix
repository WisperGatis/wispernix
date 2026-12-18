{ config, pkgs, lib, inputs, ... }:
{
  programs.steam = {
    enable = true;
    # Millennium 3.6.3 is what nixpkgs-27.05 (the main pin) ships. nixpkgs-unstable
    # ships 3.7.0, so take the Steam wrapper from unstable.
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.steamWithMillennium;
  };
}
