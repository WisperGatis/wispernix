{ config, pkgs, lib, inputs, ... }:
{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };

    settings = {
      shell = "fish";

      confirm_os_window_close = 0;
      enable_audio_bell = "no";
      window_padding_width = 10;
      hide_window_decorations = "yes";

      tab_bar_style = "powerline";
    };

    # Charge le thème généré dynamiquement par Noctalia.
    # Ce chemin est relatif à ~/.config/kitty/.
    extraConfig = ''
      include themes/noctalia.conf
    '';

    shellIntegration = {
      enableFishIntegration = true;
    };
  };

  programs.alacritty = {
    enable = true;
    
    settings = {
      general.import = ["~/.config/alacritty/themes/noctalia.toml"];

      font = {
        normal.family = "JetBrainsMono Nerd Font";
        #size 12;
      };

      window.opacity = 0.90;
    };
  };

  programs.foot = {
    enable = true;

    settings = {
      main = {
        font = "JetBrainsMono Nerd Font";
        include = "~/.config/foot/themes/noctalia";
      };

      colors-dark.alpha = "0.90";
      colors-light.alpha = "0.90";
    };
  };

  # Ratty : module Home Manager du flake orhun/ratty (installe le paquet + ratty.toml).
  # Pas de Noctalia ici : palette Kanagawa Paper (variante Ink) en dur.
  programs.ratty = {
    enable = true;

    settings = {
      window = {
        width = 960;
        height = 620;
        opacity = 0.90;
      };

      terminal = {
        default_cols = 104;
        default_rows = 32;
        scrollback = 10000;
        mouse_scroll_lines = 3;
      };

      shell.program = "fish";

      font = {
        family = "JetBrainsMono Nerd Font";
        style = "Regular";
        size = 12;
      };

      # Curseur : le rat 3D de Ratty, valeurs par défaut du projet.
      cursor = {
        model = {
          path = "CairoSpinyMouse.obj";
          scale_factor = 6.0;
          brightness = 0.5;
          x_offset = 0.5;
          plane_offset = 18.0;
          visible = true;
        };
        animation = {
          spin_speed = 1.4;
          bob_speed = 2.2;
          bob_amplitude = 0.08;
        };
      };

      theme = {
        foreground = "#C8C093"; # oldWhite
        background = "#181820"; # sumiInk1
        cursor = "#7E9CD8";     # crystalBlue

        normal = {
          black = "#16161D";   # sumiInk0
          red = "#C34043";     # autumnRed
          green = "#76946A";   # autumnGreen
          yellow = "#DCA561";  # autumnYellow
          blue = "#7E9CD8";    # crystalBlue
          magenta = "#957FB8"; # oniViolet
          cyan = "#6A9589";    # waveAqua1
          white = "#C8C093";   # oldWhite
        };

        bright = {
          black = "#727169";   # fujiGray
          red = "#E82424";     # samuraiRed
          green = "#98BB6C";   # springGreen
          yellow = "#E6C384";  # carpYellow
          blue = "#7FB4CA";    # springBlue
          magenta = "#938AA9"; # springViolet1
          cyan = "#7AA89F";    # waveAqua2
          white = "#DCD7BA";   # fujiWhite
        };
      };
    };
  };

  # WezTerm : paquet + config Lua brute (pas de module programs.wezterm,
  # pour ne dépendre d'aucune option spécifique de Home Manager).
  home.packages = [ pkgs.wezterm ];

  # Noctalia rend config/wezterm/colors/noctalia.lua (modèle) vers
  # ~/.config/wezterm/colors/noctalia.lua, même schéma que helix (home/editors.nix).
  xdg.configFile = {
    "wezterm/wezterm.lua".source = ../config/wezterm/wezterm.lua;

    "noctalia/templates/wezterm-colors.lua".source = ../config/wezterm/colors/noctalia.lua;

    "noctalia/wezterm.toml".text = ''
      [theme.templates.user.wezterm]
      input_path = "templates/wezterm-colors.lua"
      output_path = "$XDG_CONFIG_HOME/wezterm/colors/noctalia.lua"
    '';

    # Rio : config.toml statique (thème "noctalia"), couleurs rendues par Noctalia.
    # Le paquet rio est déjà installé par modules/packages.nix.
    "rio/config.toml".source = ../config/rio/config.toml;

    "noctalia/templates/rio-theme.toml".source = ../config/rio/colors/noctalia.toml;

    "noctalia/rio.toml".text = ''
      [theme.templates.user.rio]
      input_path = "templates/rio-theme.toml"
      output_path = "$XDG_CONFIG_HOME/rio/themes/noctalia.toml"
    '';
  };
}
