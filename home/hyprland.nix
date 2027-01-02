{ config, pkgs, lib, inputs, ... }:
let
  home = config.home.homeDirectory;
  wallpaperDir = "${home}/Pictures/Wallpapers";
  recordDir = "${home}/Videos/Recordings";
  screenshotDir = "${home}/Pictures/Screenshots";

  # Rofi avec le plugin emoji.
  rofi = pkgs.rofi.override { plugins = [ pkgs.rofi-emoji ]; };

  # Rofi lit le thème et les couleurs générées par Matugen.
  rofiTheme = "${home}/.config/rofi/theme.rasi";

  # Palettes classiques : la couleur primary sert de graine à Matugen. Choisir une palette applique donc
  # un thème Matugen complet à toutes les apps (mode dark par défaut, light si indiqué).
  palettes = {
    catppuccin-mocha = { primary = "#f5e0dc"; on_primary = "#1e1e2e"; surface = "#1e1e2e"; on_surface = "#cdd6f4"; surface_variant = "#313244"; tertiary = "#f9e2af"; error = "#f38ba8"; };
    catppuccin-latte = { mode = "light"; primary = "#dc8a78"; on_primary = "#eff1f5"; surface = "#eff1f5"; on_surface = "#4c4f69"; surface_variant = "#ccd0da"; tertiary = "#df8e1d"; error = "#d20f39"; };
    gruvbox-dark = { primary = "#fabd2f"; on_primary = "#282828"; surface = "#282828"; on_surface = "#ebdbb2"; surface_variant = "#3c3836"; tertiary = "#b8bb26"; error = "#fb4934"; };
    nord = { primary = "#88c0d0"; on_primary = "#2e3440"; surface = "#2e3440"; on_surface = "#d8dee9"; surface_variant = "#3b4252"; tertiary = "#a3be8c"; error = "#bf616a"; };
    rose-pine = { primary = "#c4a7e7"; on_primary = "#191724"; surface = "#191724"; on_surface = "#e0def4"; surface_variant = "#26233a"; tertiary = "#f6c177"; error = "#eb6f92"; };
    dracula = { primary = "#bd93f9"; on_primary = "#282a36"; surface = "#282a36"; on_surface = "#f8f8f2"; surface_variant = "#44475a"; tertiary = "#f1fa8c"; error = "#ff5555"; };
    tokyo-night = { primary = "#7aa2f7"; on_primary = "#1a1b26"; surface = "#1a1b26"; on_surface = "#c0caf5"; surface_variant = "#292e42"; tertiary = "#9ece6a"; error = "#f7768e"; };
    solarized-dark = { primary = "#268bd2"; on_primary = "#002b36"; surface = "#002b36"; on_surface = "#839496"; surface_variant = "#073642"; tertiary = "#859900"; error = "#dc322f"; };
    kanagawa = { primary = "#7e9cd8"; on_primary = "#1f1f28"; surface = "#1f1f28"; on_surface = "#dcd7ba"; surface_variant = "#2a2a37"; tertiary = "#dca561"; error = "#c34043"; };
    kanagawa-paper = { primary = "#7fb4ca"; on_primary = "#16161d"; surface = "#16161d"; on_surface = "#dcd7ba"; surface_variant = "#2a2a37"; tertiary = "#e6c384"; error = "#e82424"; };
  };

  # Une graine (seed) et un mode par palette, lus par hyprland-theme-apply.
  paletteDir = pkgs.linkFarm "palettes" (lib.mapAttrsToList (slug: p: {
    name = "${slug}/seed";
    path = pkgs.writeText "${slug}-seed" "seed=${p.primary}\nmode=${p.mode or "dark"}\n";
  }) palettes);

  thumbnailPython = pkgs.python3.withPackages (ps: [ ps.pillow ]);

  # Sessions Noctalia (Umbriel, Mango, driftwm) : au login, demande à Noctalia de re-rendre ses modèles
  # (matugen/templates) pour que Waybar-less apps (Steam, Heroic, tmux, ...) suivent son thème, pas celui de Hyprland.
  # Noctalia peut mettre quelques secondes à répondre, donc on réessaie jusqu'à 30 s.
  noctaliaThemeApply = pkgs.writeShellApplication {
    name = "noctalia-theme-apply";
    runtimeInputs = [ pkgs.coreutils pkgs.gnused pkgs.glib ];
    text = ''
      export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
      applied=0
      for _ in $(seq 1 30); do
        if noctalia msg templates-apply >/dev/null 2>&1; then
          applied=1
          break
        fi
        sleep 1
      done
      if [ "$applied" = 0 ]; then
        echo "noctalia-theme-apply: Noctalia n'a pas répondu" >&2
        exit 1
      fi
      # Clair/sombre selon le thème Noctalia (fond WezTerm, rendu par Noctalia), pour que les apps
      # non thémées ne restent pas sur le mode clair laissé par Hyprland.
      bg=$(sed -n 's/.*background = "#\([0-9a-fA-F]\{6\}\)".*/\1/p' "$HOME/.config/wezterm/colors/noctalia.lua" | head -1)
      cs=prefer-dark
      if [ -n "$bg" ]; then
        r=$((16#''${bg:0:2})); g=$((16#''${bg:2:2})); b=$((16#''${bg:4:2}))
        if [ $(( (299 * r + 587 * g + 114 * b) / 1000 )) -gt 128 ]; then cs=prefer-light; fi
      fi
      gsettings set org.gnome.desktop.interface color-scheme "$cs" || true
      # Helium : la couleur de Noctalia remplace celle de Hyprland (politique machine partagée).
      if [ -n "$bg" ]; then
        /run/wrappers/bin/sudo -n /run/current-system/sw/bin/helium-theme-policy "#$bg" || echo "noctalia-theme-apply: couleur Helium non appliquée (sudo)" >&2
        helium --refresh-platform-policy --no-startup-window >/dev/null 2>&1 || true
      fi
      # Zed : son thème de base (clair/sombre) suit la même luminosité, sinon onglets et gouttière restent sombres.
      zed_theme="$HOME/.config/zed/themes/noctalia.json"
      if [ -f "$zed_theme" ]; then
        app=dark
        if [ "$cs" = prefer-light ]; then app=light; fi
        sed -i "s/\"appearance\": \"[a-z]*\"/\"appearance\": \"$app\"/" "$zed_theme"
      fi
    '';
  };

  #Dernier thème choisi dans la session Hyprland (mode Matugen + fond, ou palette). Propre à Hyprland :
  # les sessions Noctalia ne le lisent pas et gardent le thème de Noctalia.
  themeStateFile = "$HOME/.local/state/wispernix/hyprland-theme";

  # Réapplique le thème Hyprland mémorisé : au démarrage de Hyprland et après chaque choix dans wallpaper-menu.
  themeApply = pkgs.writeShellApplication {
    name = "hyprland-theme-apply";
    runtimeInputs = [ pkgs.matugen pkgs.coreutils pkgs.gnused pkgs.procps pkgs.glib ];
    text = ''
      state_file="${themeStateFile}"
      [ -f "$state_file" ] || exit 0
      mode=$(sed -n 's/^mode=//p' "$state_file")
      wallpaper=$(sed -n 's/^wallpaper=//p' "$state_file")
      palette=$(sed -n 's/^palette=//p' "$state_file")
      scheme=""
      if [ -n "$mode" ]; then
        [ -f "$wallpaper" ] || exit 0
        matugen image "$wallpaper" --mode "$mode"
        scheme=$mode
      elif [ -n "$palette" ] && [ -f "${paletteDir}/$palette/seed" ]; then
        seed=$(sed -n 's/^seed=//p' "${paletteDir}/$palette/seed")
        pmode=$(sed -n 's/^mode=//p' "${paletteDir}/$palette/seed")
        matugen color hex "$seed" --mode "$pmode"
        scheme=$pmode
      fi
      # Clair/sombre pour les apps qui suivent la préférence système (Helium/Chromium, GTK, portails).
      if [ "$scheme" = light ]; then cs=prefer-light; else cs=prefer-dark; fi
      # Le schéma org.gnome.desktop.interface n'est pas toujours installé : on pointe vers celui de nixpkgs.
      export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
      gsettings set org.gnome.desktop.interface color-scheme "$cs" || true
      # Helium : couleur du navigateur (politique machine), via le script racine autorisé par sudo.
      helium_color="$HOME/.config/wispernix/helium-theme/color.txt"
      if [ -f "$helium_color" ]; then
        /run/wrappers/bin/sudo -n /run/current-system/sw/bin/helium-theme-policy "$(tr -d '[:space:]' < "$helium_color")" || echo "hyprland-theme-apply: couleur Helium non appliquée (sudo)" >&2
        helium --refresh-platform-policy --no-startup-window >/dev/null 2>&1 || true
      fi
      # Zed : base clair/sombre alignée sur le thème Hyprland (même fichier que Noctalia).
      zed_theme="$HOME/.config/zed/themes/noctalia.json"
      if [ -f "$zed_theme" ]; then
        app=dark
        if [ "$cs" = prefer-light ]; then app=light; fi
        sed -i "s/\"appearance\": \"[a-z]*\"/\"appearance\": \"$app\"/" "$zed_theme"
      fi
      pkill -SIGUSR2 waybar || true
    '';
  };

  # Fond d'écran : choix du thème (Matugen clair/sombre ou palette), puis image en grille de miniatures.
  wallpaperMenu = pkgs.writeShellApplication {
    name = "wallpaper-menu";
    runtimeInputs = [ rofi pkgs.awww pkgs.findutils pkgs.coreutils themeApply ];
    text = ''
      grid='listview { columns: 4; lines: 3; } element { orientation: vertical; } element-icon { size: 9em; }'
      # Génération en arrière-plan pendant le choix du thème, sans retarder le menu.
      ${thumbnailPython}/bin/python3 ${../config/rofi/wallpaper-thumbnails.py} warm "${wallpaperDir}" >/dev/null 2>&1 &
      theme=$(printf 'Matugen Dark\nMatugen Light\n%s\n' "$(ls ${paletteDir})" | rofi -dmenu -p "Theme" -theme ${rofiTheme}) || exit 0
      case "$theme" in
        "Matugen Dark") mode=dark ;;
        "Matugen Light") mode=light ;;
        *) mode="" ;;
      esac
      # Chaque entrée affiche le nom et une miniature (\0icon).
      img=$(${thumbnailPython}/bin/python3 ${../config/rofi/wallpaper-thumbnails.py} list "${wallpaperDir}" \
        | rofi -dmenu -show-icons -p "Wallpaper" \
        -theme ${rofiTheme} -theme-str "$grid") || exit 0
      [ -n "$img" ] || exit 0
      path="${wallpaperDir}/$img"
      awww img "$path" --transition-type grow
      state_file="${themeStateFile}"
      mkdir -p "$(dirname "$state_file")"
      if [ -n "$mode" ]; then
        printf 'mode=%s\nwallpaper=%s\n' "$mode" "$path" > "$state_file"
      else
        [ -d "${paletteDir}/$theme" ] || exit 1
        printf 'palette=%s\n' "$theme" > "$state_file"
      fi
      hyprland-theme-apply
    '';
  };

  # Historique du presse-papiers (alimenté par wl-paste/cliphist au démarrage de Hyprland).
  clipboardMenu = pkgs.writeShellApplication {
    name = "clipboard-menu";
    runtimeInputs = [ rofi pkgs.cliphist pkgs.wl-clipboard ];
    text = ''
      entry=$(cliphist list | rofi -dmenu -p "Clipboard" -theme ${rofiTheme}) || exit 0
      [ -n "$entry" ] || exit 0
      printf '%s' "$entry" | cliphist decode | wl-copy
    '';
  };

  # Captures : région, écran entier, fenêtre active, ou menu. Copie dans le presse-papiers.
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = [ pkgs.grim pkgs.slurp pkgs.jq pkgs.wl-clipboard pkgs.libnotify pkgs.unstable.hyprland rofi pkgs.coreutils ];
    text = ''
      mode=''${1:-menu}
      if [ "$mode" = menu ]; then
        choice=$(printf 'Region\nFull screen\nWindow\n' | rofi -dmenu -p "Capture" -theme ${rofiTheme}) || exit 0
        case "$choice" in
          Region) mode=region ;;
          "Full screen") mode=full ;;
          Window) mode=window ;;
          *) exit 0 ;;
        esac
      fi
      mkdir -p "${screenshotDir}"
      file="${screenshotDir}/$(date +%Y-%m-%d_%H-%M-%S).png"
      case "$mode" in
        region)
          geom=$(slurp) || exit 0
          grim -g "$geom" "$file" ;;
        full)
          grim "$file" ;;
        window)
          geom=$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
          grim -g "$geom" "$file" ;;
        *) exit 0 ;;
      esac
      wl-copy < "$file"
      notify-send "Capture enregistrée" "$file"
    '';
  };

  # Menu de session (clic droit sur le logo) : verrouiller, déconnecter, redémarrer, éteindre.
  # Les actions destructives demandent une confirmation.
  sessionMenu = pkgs.writeShellApplication {
    name = "session-menu";
    runtimeInputs = [ rofi pkgs.systemd pkgs.unstable.hyprland pkgs.procps ];
    text = ''
      choice=$(printf 'Lock\nLog out\nReboot\nShut down\n' | rofi -dmenu -p "Session" -theme ${rofiTheme}) || exit 0
      confirm() {
        answer=$(printf 'No\nYes\n' | rofi -dmenu -p "$1 ?" -theme ${rofiTheme}) || return 1
        [ "$answer" = "Yes" ]
      }
      case "$choice" in
        Lock) hyprlock ;;
        "Log out") confirm "Log out" && hyprctl dispatch "hl.dsp.exit()" ;;
        Reboot) confirm "Reboot" && systemctl reboot ;;
        "Shut down") confirm "Shut down" && systemctl poweroff ;;
      esac
    '';
  };

  # Enregistrement d'écran : bascule wf-recorder ; "status" pour Waybar.
  screenRecord = pkgs.writeShellApplication {
    name = "screen-record";
    runtimeInputs = [ pkgs.wf-recorder pkgs.procps pkgs.coreutils pkgs.libnotify ];
    text = ''
      case "''${1:-toggle}" in
        status)
          if pgrep -x wf-recorder >/dev/null; then
            printf '{"text":"REC","class":"recording","tooltip":"Enregistrement en cours"}\n'
          else
            printf '{"text":"REC","class":"idle","tooltip":"Demarrer l enregistrement"}\n'
          fi
          ;;
        toggle)
          if pgrep -x wf-recorder >/dev/null; then
            pkill -INT -x wf-recorder
            notify-send "Enregistrement sauvegardé" "${recordDir}"
          else
            mkdir -p "${recordDir}"
            wf-recorder -f "${recordDir}/$(date +%Y-%m-%d_%H-%M-%S).mp4" &
            notify-send "Enregistrement démarré"
          fi
          ;;
      esac
    '';
  };

  # Python avec pygobject pour le calendrier GTK.
  calendarPython = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);

  # Typelibs GObject Introspection dont le calendrier a besoin (GTK3 + layer-shell).
  calendarTypelibs = lib.makeSearchPath "lib/girepository-1.0" [
    pkgs.gtk3
    pkgs.gtk-layer-shell
    pkgs.glib
    pkgs.gdk-pixbuf
    pkgs.pango
    pkgs.harfbuzz
    pkgs.at-spi2-core
    pkgs.gobject-introspection
  ];

  # Calendrier interactif (clic droit sur l'horloge) : fenêtre GTK3 layer-shell sous la barre,
  # couleurs lues dans ~/.config/waybar/colors.css (Matugen ou palette fixe).
  # Un second appel referme la fenêtre déjà ouverte.
  calendarPopup = pkgs.writeShellApplication {
    name = "calendar-popup";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      lock="''${XDG_RUNTIME_DIR:-/tmp}/calendar-popup.pid"
      if [ -f "$lock" ] && kill -0 "$(cat "$lock")" 2>/dev/null; then
        kill "$(cat "$lock")"
        exit 0
      fi
      echo $$ > "$lock"
      export GI_TYPELIB_PATH="${calendarTypelibs}"
      # gtk-layer-shell doit être chargé avant libwayland-client.
      export LD_PRELOAD="${pkgs.gtk-layer-shell}/lib/libgtk-layer-shell.so"
      exec ${calendarPython}/bin/python3 ${../config/waybar/calendar-popup.py}
    '';
  };

  # Variante Rofi du calendrier : navigation de mois en mois, thème Matugen. À échanger avec
  # calendar-popup dans on-click-right de l'horloge pour comparer.
  calendarRofi = pkgs.writeShellApplication {
    name = "calendar-rofi";
    runtimeInputs = [ rofi pkgs.util-linux pkgs.coreutils ];
    text = ''
      offset=0
      while true; do
        first=$(date -d "$(date +%Y-%m-01) $offset month" +%Y-%m-%d)
        month=$(date -d "$first" +%-m)
        year=$(date -d "$first" +%Y)
        title=$(cal -m "$month" "$year" | sed -n 1p | sed 's/^ *//')
        grid=$(cal -m "$month" "$year" | tail -n +2)
        choice=$(printf '‹ Previous month\n%s\n› Next month\n' "$grid" \
          | rofi -dmenu -p "$title" -theme ${rofiTheme} \
              -theme-str 'window { width: 24em; } listview { lines: 9; } element-text { font: "JetBrainsMono Nerd Font 12"; }') || exit 0
        case "$choice" in
          "‹ Previous month") offset=$((offset - 1)) ;;
          "› Next month") offset=$((offset + 1)) ;;
          *) exit 0 ;;
        esac
      done
    '';
  };

  # Infos matériel pour Waybar (CPU, mémoire, GPU AMD) : une ligne JSON toutes les 2 s,
  # avec une classe warning / critical et un tooltip détaillé (températures, fréquences...).
  hwMonitor = pkgs.writeShellApplication {
    name = "hw-monitor";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      exec ${pkgs.python3}/bin/python3 -I ${../config/waybar/hw-monitor.py} "$@"
    '';
  };

  # SwayNotificationCenter réservé à Hyprland. Le paquet installe un service D-Bus qui revendique
  # org.freedesktop.Notifications : dans le profil, il pourrait démarrer dans les autres sessions
  # (Noctalia, Umbriel, niri...) et leur voler le démon de notifications. On n'installe donc que deux
  # wrappers (pas de fichiers D-Bus ni systemd) ; swaync refuse de démarrer hors de Hyprland.
  swayncDaemon = pkgs.writeShellApplication {
    name = "swaync";
    text = ''
      if [ -z "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        echo "swaync : réservé à la session Hyprland (les autres sessions utilisent Noctalia)." >&2
        exit 0
      fi
      # Config et style par défaut du paquet (le paquet n'est plus dans le profil).
      export XDG_CONFIG_DIRS="${pkgs.swaynotificationcenter}/etc/xdg:''${XDG_CONFIG_DIRS:-/etc/xdg}"
      exec ${pkgs.swaynotificationcenter}/bin/swaync "$@"
    '';
  };
  swayncClient = pkgs.writeShellApplication {
    name = "swaync-client";
    text = ''
      exec ${pkgs.swaynotificationcenter}/bin/swaync-client "$@"
    '';
  };

  # Volume et micro au clavier : règle le niveau puis affiche un petit OSD (notification swaync
  # qui se remplace d'elle-même, avec barre de progression).
  volumeCtl = pkgs.writeShellApplication {
    name = "volume-ctl";
    runtimeInputs = [ pkgs.wireplumber pkgs.libnotify pkgs.coreutils pkgs.gawk ];
    text = ''
      action=''${1:-up}
      case "$action" in
        up|down|mute) target=@DEFAULT_AUDIO_SINK@; kind=volume ;;
        mic-up|mic-down|mic-mute) target=@DEFAULT_AUDIO_SOURCE@; kind=micro ;;
        *) exit 1 ;;
      esac
      case "$action" in
        up|mic-up) wpctl set-mute "$target" 0; wpctl set-volume -l 1 "$target" 5%+ ;;
        down|mic-down) wpctl set-volume "$target" 5%- ;;
        mute|mic-mute) wpctl set-mute "$target" toggle ;;
      esac

      # Sortie de wpctl : "Volume: 0.45" ou "Volume: 0.45 [MUTED]".
      info=$(wpctl get-volume "$target")
      percent=$(printf '%s\n' "$info" | awk '{ printf "%d", $2 * 100 + 0.5 }')
      case "$info" in *MUTED*) muted=1 ;; *) muted=0 ;; esac

      if [ "$kind" = volume ]; then
        title="Volume"
        if [ "$muted" = 1 ]; then icon=audio-volume-muted
        elif [ "$percent" -lt 34 ]; then icon=audio-volume-low
        elif [ "$percent" -lt 67 ]; then icon=audio-volume-medium
        else icon=audio-volume-high
        fi
      else
        title="Micro"
        if [ "$muted" = 1 ]; then icon=microphone-sensitivity-muted; else icon=microphone-sensitivity-high; fi
      fi

      if [ "$muted" = 1 ]; then body="Muet"; value=0; else body="$percent %"; value=$percent; fi
      notify-send -a osd -t 1500 -u low -i "$icon" \
        -h "string:x-canonical-private-synchronous:osd-$kind" \
        -h "int:value:$value" "$title" "$body"
    '';
  };

  # Shaders d'écran (Hyprland) : menu Rofi pour choisir un shader ou le désactiver ("off" pour couper direct).
  # Le choix est mémorisé (hypr-shader) et relu par hyprland.lua au démarrage et au rechargement.
  # Sous Umbriel, pas de menu : les raccourcis de config/umbriel/config.toml pilotent la pool d'effets.
  shaderMenu = pkgs.writeShellApplication {
    name = "shader-menu";
    runtimeInputs = [ rofi pkgs.unstable.hyprland pkgs.coreutils pkgs.gnused pkgs.gawk ];
    text = ''
      dir="$HOME/.config/hypr/shaders"
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/hypr-shader"
      apply() {
        hyprctl dispatch "hl.config({ decoration = { screen_shader = \"$1\" } })"
        mkdir -p "$(dirname "$state")"
        printf '%s\n' "$1" > "$state"
      }
      if [ "''${1:-menu}" = off ]; then
        apply ""
        exit 0
      fi
      # Chaque shader porte son nom dans une ligne "// Name: ...".
      list=$(for f in "$dir"/*.frag; do
        [ -e "$f" ] || continue
        label=$(sed -n 's|^// Name: *||p' "$f" | head -n 1)
        printf '%s\t%s\n' "''${label:-$(basename "$f" .frag)}" "$f"
      done)
      choice=$( { printf 'Off (disabled)\n'; printf '%s\n' "$list" | cut -f1; } \
        | rofi -dmenu -p "Shader" -theme ${rofiTheme}) || exit 0
      if [ "$choice" = "Off (disabled)" ]; then
        apply ""
      else
        path=$(printf '%s\n' "$list" | awk -F'\t' -v c="$choice" '$1 == c { print $2; exit }')
        [ -n "$path" ] && apply "$path"
      fi
    '';
  };

in
{
  # Hyprland : le fichier Lua est dans le dépôt et lié par Nix.
  # Le module HM Hyprland est désactivé pour éviter qu'il génère son propre hyprland.lua.
  wayland.windowManager.hyprland.enable = false;

  xdg.configFile."hypr/hyprland.lua".source = ../config/hyprland/hyprland.lua;
  xdg.configFile."hypr/shaders" = { source = ../config/hyprland/shaders; recursive = true; };

  # Plugin Lua split-monitor-workspaces (Hyprland >= 0.55). Chargé par require dans hyprland.lua.
  xdg.configFile."hypr/plugins/split-monitor-workspaces".source = inputs.split-monitor-workspaces;

  # Rofi : menu de lancement, émojis en mode "emoji", thème Matugen.
  xdg.configFile."rofi/config.rasi".text = ''
    configuration {
      modi: "drun,run,window,emoji";
      show-icons: true;
      drun-display-format: "{name}";
      display-drun: "Apps";
      display-run: "Run";
      display-window: "Window";
      display-emoji: "Emoji";
    }

    @theme "${rofiTheme}"
  '';
  xdg.configFile."rofi/theme.rasi".source = ../config/rofi/theme.rasi;

  # Matugen écrit colors.rasi et colors.css ; avant le premier passage, on pose des valeurs par défaut
  # pour que Rofi et Waybar puissent lire leurs fichiers (un import manquant les bloque).
  home.activation.matugenDefaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rofi_colors="$HOME/.config/rofi/colors.rasi"
    waybar_colors="$HOME/.config/waybar/colors.css"
    if [ ! -e "$rofi_colors" ]; then
      run install -D -m 644 ${../config/rofi/colors-default.rasi} "$rofi_colors"
    fi
    if [ ! -e "$waybar_colors" ]; then
      run install -D -m 644 ${../config/waybar/colors-default.css} "$waybar_colors"
    fi
  '';

  # Matugen : modèles pour Waybar et Rofi.
  xdg.configFile."matugen/config.toml".source = ../config/matugen/config.toml;
  xdg.configFile."matugen/templates/waybar.css".source = ../config/matugen/templates/waybar.css;
  xdg.configFile."matugen/templates/rofi.rasi".source = ../config/matugen/templates/rofi.rasi;
  xdg.configFile."matugen/templates/tmux.conf".source = ../config/matugen/templates/tmux.conf;
  xdg.configFile."matugen/templates/fastfetch-logo.jsonc".source = ../config/matugen/templates/fastfetch-logo.jsonc;
  xdg.configFile."matugen/templates/fish-palette.toml".source = ../config/matugen/templates/fish-palette.toml;
  xdg.configFile."matugen/templates/heroic.css".source = ../config/matugen/templates/heroic.css;
  xdg.configFile."matugen/templates/millennium.css".source = ../config/matugen/templates/millennium.css;
  xdg.configFile."matugen/templates/nvim-matugen.lua".source = ../config/matugen/templates/nvim-matugen.lua;
  # Modèles Noctalia réutilisés par Matugen : copiés dans ~/.config/matugen/templates pour que Matugen
  # ne dépende plus de ~/.config/noctalia (un fichier manquant faisait échouer toute la passe).
  xdg.configFile."matugen/templates/wezterm-colors.lua".source = config.xdg.configFile."noctalia/templates/wezterm-colors.lua".source;
  xdg.configFile."matugen/templates/zed-theme.json".source = config.xdg.configFile."noctalia/templates/zed-theme.json".source;
  xdg.configFile."matugen/templates/helium-manifest.json".source = config.xdg.configFile."noctalia/templates/helium-manifest.json".source;
  xdg.configFile."wispernix/helium-theme/.keep".text = "";
  xdg.configFile."matugen/templates/helium-color.txt".source = ../config/helium/colors/color.txt;
  xdg.configFile."matugen/templates/vesktop-noctalia.css".source = ../config/matugen/templates/vesktop-noctalia.css;
  xdg.configFile."matugen/templates/rio-theme.toml".source = config.xdg.configFile."noctalia/templates/rio-theme.toml".source;
  xdg.configFile."matugen/templates/helix-theme.toml".source = config.xdg.configFile."noctalia/templates/helix-theme.toml".source;
  xdg.configFile."matugen/templates/zellij-theme.kdl".source = config.xdg.configFile."noctalia/templates/zellij-theme.kdl".source;
  # Dossier des thèmes Heroic, créé d'avance pour que matugen puisse y écrire avant le premier lancement de Heroic.
  xdg.configFile."heroic/themes/.keep".text = "";

  # Verrouillage et veille : hyprlock verrouille, hypridle éteint l'écran puis verrouille.
  programs.hyprlock.enable = true;

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";
      };
      listener = [
        {
          # 10 min : écran éteint.
          timeout = 600;
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
        {
          # 15 min : verrouillage.
          timeout = 900;
          on-timeout = "loginctl lock-session";
        }
      ];
    };
  };

  home.packages = [
    wallpaperMenu
    themeApply
    noctaliaThemeApply
    clipboardMenu
    sessionMenu
    screenshot
    screenRecord
    calendarPopup
    calendarRofi
    hwMonitor
    volumeCtl
    shaderMenu
    pkgs.playerctl
    rofi
    pkgs.awww
    pkgs.wf-recorder
    pkgs.libnotify
    pkgs.matugen
    pkgs.hyprcursor
    swayncDaemon
    swayncClient
    pkgs.networkmanagerapplet
    pkgs.grim
    pkgs.slurp
    pkgs.cliphist
    pkgs.wl-clipboard
  ];
}
