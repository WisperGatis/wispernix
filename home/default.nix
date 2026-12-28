{ config, pkgs, lib, inputs, ... }:

let
  # Les deux thèmes sont empaquetés séparément. Pour changer de curseur,
  # modifier uniquement activeCursorTheme ci-dessous.
  mkCursorTheme = name: pkgs.stdenvNoCC.mkDerivation {
    pname = "${name}-cursor-theme";
    version = "1.0";
    src = ../config/cursors/${name};
    dontBuild = true;

    installPhase = ''
      mkdir -p "$out/share/icons/${name}"
      cp -r "$src"/. "$out/share/icons/${name}/"
    '';
  };

  cursorThemes = {
    Aemeath = mkCursorTheme "Aemeath";
    Kama = mkCursorTheme "Kama";
    Alice_Kuonji = mkCursorTheme "Alice_Kuonji";
    Saber = mkCursorTheme "Saber";
    Chisa = mkCursorTheme "Chisa";
    Aemeath_sunglasses = mkCursorTheme "Aemeath_sunglasses";
    remielle_black = mkCursorTheme "remielle_black";
    remielle_white = mkCursorTheme "remielle_white";
    Arlecchino = mkCursorTheme "Arlecchino";
    ellen = mkCursorTheme "ellen";
    Rio = mkCursorTheme "Rio";
    Cinderella = mkCursorTheme "Cinderella";
    jalter = mkCursorTheme "jalter";
    jalter0 = mkCursorTheme "jalter0";
    evernight = mkCursorTheme "evernight";
    shorekeeper = mkCursorTheme "shorekeeper";
    furina = mkCursorTheme "furina";
    galbrena_default = mkCursorTheme "galbrena_default";
    galbrena_gold = mkCursorTheme "galbrena_gold";
    vivan = mkCursorTheme "vivan";
    robin = mkCursorTheme "robin";
    castorice = mkCursorTheme "castorice";
    nero = mkCursorTheme "nero";
    mika = mkCursorTheme "mika";
    arcueid = mkCursorTheme "arcueid";
    seia = mkCursorTheme "seia";
    BB = mkCursorTheme "BB";
    morgan = mkCursorTheme "morgan";
    Anis_star1 = mkCursorTheme "Anis_star1";
    Syndy_crystal_wave = mkCursorTheme "Syndy_crystal_wave";
    scarlet_goddeath = mkCursorTheme "scarlet_goddeath";
    liberalio = mkCursorTheme "liberalio";
    himari = mkCursorTheme "himari";
    dorothy = mkCursorTheme "dorothy";
    padoru = mkCursorTheme "padoru";
    scatt = mkCursorTheme "scatt";

    #liberalio_test = mkCursorTheme "liberalio_test";

    # Ben cursors converted using currust since they somehow renders better in size via this path.
    BBWin = mkCursorTheme "BBWin";
    Kawin = mkCursorTheme "Kawin";
    Arcuwin = mkCursorTheme "Arcuwin";
    mikawin = mkCursorTheme "mikawin";
  };

  activeCursorTheme = "remielle_black";
  activeCursorPackage = builtins.getAttr activeCursorTheme cursorThemes;

in
{
  imports = [
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.simple-wallpaper-engine.homeManagerModules.default
    inputs.ratty.homeManagerModules.default

    ./packages.nix
    ./fastfetch.nix
    ./shell.nix
    ./terminals.nix
    ./luciole.nix
    ./multiplexers.nix
    ./editors.nix
    ./obsidian.nix
    ./apps.nix
    ./desktop.nix
    ./driftwm.nix
    ./hyprland.nix
    ./waybar.nix
  ];

  home.username = "wisp";
  home.homeDirectory = "/home/wisp";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
  programs.simple-wallpaper-engine.enable = true;

  # KWallet off for this user: no wallet to create, unlock or prompt for.
  xdg.configFile."kwalletrc".text = ''
    [Wallet]
    Enabled=false
  '';

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.npm-global/bin"
    "$HOME/.local/share/pnpm"
    "$HOME/.bun/bin"
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    TERMINAL = "kitty";

    # Disponible aux applis XWayland et aux applis qui lisent XCursor.
    XCURSOR_THEME = activeCursorTheme;
    XCURSOR_SIZE = "24";
  };

  # Pas de gestion GTK ici : Noctalia / Matugen s'en charge.
  home.pointerCursor = {
    enable = true;
    package = activeCursorPackage;
    name = activeCursorTheme;
    size = 24;

    gtk.enable = false;
    x11.enable = true;
  };
  
  gtk.iconTheme = {
    name = "Dracula";
    package = pkgs.dracula-icon-theme;  
  };

  #programs.simple-wallpaper-engine.enable = true;
}
