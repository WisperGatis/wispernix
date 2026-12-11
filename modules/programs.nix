{ config, pkgs, lib, inputs, ... }:
{
  programs.firefox.enable = true;

  programs.npm.enable = true;

  programs.fish.enable = true;
  # 26.11 : fish 4.9.3 n'embarque plus tools/create_manpage_completions.py,
  # mais nixos/modules/programs/fish.nix s'appuie encore sur ce chemin pour
  # générer les completions depuis les man pages → build cassé pour tous les
  # paquets avec man pages (alacritty, etc). Bug upstream, pas réparable ici :
  # on désactive la génération en attendant le correctif nixpkgs.
  programs.fish.generateCompletions = false;

  programs.nix-ld = {
    enable = true;
    # Libs dynamiques pour les binaires précompilés / build.rs de `cargo install`
    libraries = with pkgs; [ openssl zlib stdenv.cc.cc.lib curl libgit2 ];
  };

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
  programs.appimage.package = pkgs.appimage-run.override
  {
    extraPkgs = pkgs: 
    [
      pkgs.icu
      pkgs.libxcrypt-legacy
      pkgs.python312
      pkgs.python312Packages.torch
    ];
  };
}
