{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/default.nix
  ];

  # Stop pulling every package's "doc" output into the system path. Right now
  # that drags in python3.14-doc, whose build fails on the pinned nixpkgs
  # (sphinx can't find tools/static/search_scorer.js), breaking the rebuild.
  documentation.doc.enable = false;

  system.stateVersion = "26.05";
}
