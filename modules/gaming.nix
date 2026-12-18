{ config, pkgs, lib, inputs, ... }:
let
  # Millennium 3.6.3 is what the main nixpkgs pin ships. nixpkgs-unstable
  # ships 3.7.0, so take the Steam wrapper from an unstable import. Steam is
  # unfree, so allow unfree here too, as modules/nix.nix does for the system.
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  programs.steam = {
    enable = true;
    package = unstable.steamWithMillennium;
  };
}
