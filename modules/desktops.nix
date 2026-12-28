{ config, pkgs, lib, inputs, ... }:
{
  security.polkit.enable = true;

  # Entrée de session driftwm pour le login (module driftwm, voir home/driftwm.nix).
  programs.driftwm.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Very fun lines for KDE wallet.
  # THIS IS ON HOLD.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd = {
    enableGnomeKeyring = true;
    kwallet.enable = false;
  };
  # Plasma 6 turns on pam_kwallet for the `login` and `kde` PAM services, which
  # auto-unlocks the wallet at every KDE login. Force it off so KWallet never
  # gets unlocked by PAM (mkForce needed: plasma6 sets these to true).
  security.pam.services.login.kwallet.enable = lib.mkForce false;
  security.pam.services.kde.kwallet.enable = lib.mkForce false;

  services.desktopManager.plasma6.enable = true;
  services.desktopManager.budgie.enable = true;

  environment.sessionVariables.NIX_GSETTINGS_OVERRIDES_DIR =
  lib.mkForce "${pkgs.gnome-gsettings-overrides or pkgs.budgie-desktop}/share/gsettings-schemas/nixos-gsettings-overrides/glib-2.0/schemas";

  programs.niri.enable = true;
  # 26.11 : plasma6 et niri fixent tous deux defaultSession par défaut,
  # ce qui entre en conflit (même priorité, valeurs différentes). On force niri.
  services.displayManager.defaultSession = lib.mkForce "niri";
  # Hyprland 0.57 (unstable). The portal comes from the same set so the two match.
  programs.hyprland = {
    enable = true;
    package = pkgs.unstable.hyprland;
    portalPackage = pkgs.unstable.xdg-desktop-portal-hyprland;
  };
  # hyprlock needs its own PAM service to check the password.
  programs.hyprlock.enable = true;
  security.pam.services.hyprlock = { };
  # Power profiles (performance / balanced / power-saver) for the desktop.
  services.power-profiles-daemon.enable = true;
  programs.mango.enable = true;
  services.desktopManager.gnome.enable = true;
  programs.dconf.enable = true;
  services.xserver.enable = true;
  services.displayManager.sessionPackages = [
    pkgs.unstable.mango

    # Umbriel session entry (uses its start-umbriel launcher).
    ((pkgs.runCommand "umbriel-session"
      { passthru.providedSessions = [ "umbriel" ]; }
      ''
        mkdir -p $out/share/wayland-sessions
        cat > $out/share/wayland-sessions/umbriel.desktop <<EOF
        [Desktop Entry]
        Name=Umbriel
        Comment=Umbriel Wayland compositor
        Exec=${pkgs.unstable.umbriel}/bin/start-umbriel
        Type=Application
        DesktopNames=Umbriel
        EOF
      ''))
  ];

  # 26.11 : enableSystemMonitoring/enableVPN/enableDynamicTheming/
  # enableAudioWavelength/enableCalendarEvents n'ont plus d'effet (fonctionnalités
  # désormais intégrées par défaut ou détectées à l'exécution) : retirés.
  programs.dux-shell = {
    enable = true;

    systemd = {
      enable = false;
    };
  };

  # Ajouter COSMIC.
  services.desktopManager.cosmic = {
    enable = true;
    xwayland.enable = true;
  };

  # GPU screen recorder?
  programs.gpu-screen-recorder = {
    enable = true;
  };

  programs.ssh.askPassword = lib.mkForce
  "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";

  # 26.11 : services.desktopManager.cosmic fixe déjà qt.platformTheme =
  # mkDefault "qt5ct" (qui pilote QT_QPA_PLATFORMTHEME via qt.nix) — c'est
  # la valeur qui active qt5ct/qt6ct. Notre ancien réglage manuel de
  # QT_QPA_PLATFORMTHEME via environment.sessionVariables entrait en
  # conflit direct avec ça une fois réinjecté dans environment.variables
  # (même priorité). On retire ce réglage et on laisse le défaut cosmic.
  # `cargo install` : cargo appelle `rustc -vV` via le PATH. Un
  # sessionVariables.PATH = "$HOME/.cargo/bin:$PATH" n'est pas développé par
  # pam_env (PATH écrasé / rustc introuvable selon la session), et rustup
  # (shims cargo/rustc sans toolchain) masque le rustc de nixpkgs.
  # → on pointe cargo explicitement vers le rustc Nix (RUSTC) et on ajoute
  #   ~/.cargo/bin au PATH via extraInit (shell, donc $PATH bien développé).
  environment.sessionVariables = {
    RUSTC = "${pkgs.rustc}/bin/rustc";
    RUSTDOC = "${pkgs.rustc}/bin/rustdoc";
  };
  environment.extraInit = ''
    export PATH="$HOME/.cargo/bin:$PATH"
  '';
}
