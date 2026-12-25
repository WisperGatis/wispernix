{ config, pkgs, lib, inputs, ... }:

# driftwm : port de config/umbriel/config.toml (Umbriel = base mango + raccourcis niri).
# Umbriel est un compositeur en colonnes (scrolling) avec workspaces ; driftwm est un canvas
# infini. Les réglages sans équivalent (workspaces, scrolling/dwindle, scratchpads, shaders
# d'écran, animations par ressort) sont laissés de côté, voir les commentaires.
{
  imports = [ inputs.driftwm.homeModules.driftwm ];

  wayland.windowManager.driftwm = {
    enable = true;

    settings = {
      mod_key = "super";
      focus_follows_mouse = true;      # Umbriel: follows_mouse = "always"
      focus_placement = "center";
      window_placement = "auto";

      # Mêmes programmes que Umbriel (exec_once).
      autostart = [
        "noctalia"
        "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
        "gsettings set org.gnome.desktop.interface cursor-theme 'Aemeath'"
        "gsettings set org.gnome.desktop.interface cursor-size 24"
        "wl-paste --type text --watch cliphist store"
        "wl-paste --type image --watch cliphist store"
      ];

      env = {
        XCURSOR_THEME = "himari";
        XCURSOR_SIZE = "24";
        QT_QPA_PLATFORMTHEME = "qt6ct";
      };

      input.keyboard = {
        layout = "ch";
        variant = "fr";
      };

      cursor = {
        theme = "himari";
        size = 24;
      };

      # Fond d'écran : même image que config/../assets/limine/wallpaper.png (fichier du projet
      # limine-wallpaper-cropped.png, identique visuellement). "wallpaper" = image fixe, qui ne bouge pas avec le canvas.
      background = {
        type = "wallpaper";
        path = "${../assets/limine/wallpaper.png}";
      };

      # Umbriel [appearance] : bordures et coins. Opacité : 0.92 focus / 0.75 hors focus.
      decorations = {
        border_width = 3;
        corner_radius = 14;
        opacity = 0.75;
        opacity_focused = 0.92;
        blur = true;                   # Umbriel: [[window_rule]] blur = true
      };

      # Umbriel [appearance.blur] : passes = 2, radius = 6 (approximé par blur_radius).
      effects = {
        blur_radius = 6;
      };

      # Umbriel [layout.struts] 5 + gap 5 ; l'anneau extérieur de mango était 10.
      snap = {
        gap = 5;
        outer_gap = 10;
      };

      # Umbriel [output.*] : DP-2 à gauche, DP-1 à droite. driftwm veut un taux entier (143.98 -> 144).
      outputs = [
        {
          name = "DP-2";
          mode = "1920x1080@144";
          position = [ 0 0 ];
          scale = 1.0;
        }
        {
          name = "DP-1";
          mode = "1920x1080@144";
          position = [ 1920 0 ];
          scale = 1.0;
        }
      ];

      # Umbriel [[window_rule]] Steam : plein écran, opaque, sans flou.
      window_rules = [
        {
          app_id = "/^steam_app_\\d+$/";
          fullscreen = true;
          opacity = 1.0;
          blur = false;
        }
      ];

      keybindings = {
        # --- Noctalia (identique à Umbriel / niri) ---
        "mod+space"        = "spawn noctalia msg panel-toggle launcher";
        "mod+e"            = "spawn noctalia msg panel-toggle control-center";
        "mod+o"            = "spawn noctalia msg settings-toggle";
        "mod+v"            = "spawn noctalia msg panel-toggle clipboard";
        "mod+n"            = "spawn noctalia msg panel-toggle noctalia/notes:panel";
        "mod+shift+w"      = "spawn noctalia msg panel-toggle wallpaper";
        "mod+shift+escape" = "spawn noctalia msg session-menu-toggle";
        "Print"            = "spawn noctalia msg screenshot-region";
        "mod+shift+r"      = "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";

        # --- Apps / session ---
        "mod+t"       = "spawn kitty";
        "mod+shift+e" = "quit";
        "mod+ctrl+r"  = "reload-config";

        # --- Focus / vue ---
        "mod+tab"   = "cycle-windows forward";
        "mod+i"     = "zoom-to-fit";        # Umbriel overview-toggle
        "mod+shift+f" = "toggle-fullscreen";

        # --- Taille (Umbriel: primary extent ± et hauteur) ---
        "mod+shift+minus"  = "shrink-window down";
        "mod+shift+equal"  = "grow-window down";

        # Umbriel: Mod+W window-toggle-floating, Mod+L layout scrolling/dwindle,
        # Mod+1..0 workspaces, scratchpads Mod+B/S/T : pas d'équivalent dans driftwm.
      };
    };
  };
}
