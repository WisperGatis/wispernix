# Couleur du navigateur Helium suivant le thème Hyprland.
# Helium lit la politique machine BrowserThemeColor dans /etc (racine), qui prime sur le thème
# du dossier. Seul ce script peut l'écrire, via une règle sudo sans mot de passe limitée à ce chemin.
{ pkgs, ... }:
let
  heliumThemePolicy = pkgs.writeShellApplication {
    name = "helium-theme-policy";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      color="''${1:-}"
      if [[ ! "$color" =~ ^#[0-9a-fA-F]{6}$ ]]; then
        echo "helium-theme-policy: couleur invalide" >&2
        exit 1
      fi
      for dir in /etc/chromium/policies/managed /etc/helium/policies/managed; do
        install -d -m 0755 "$dir"
        tmp="$dir/.wispernix-theme.tmp"
        printf '{"BrowserThemeColor": "%s"}\n' "$color" > "$tmp"
        chmod 0644 "$tmp"
        mv -f "$tmp" "$dir/wispernix-theme.json"
      done
    '';
  };
in
{
  environment.systemPackages = [ heliumThemePolicy ];

  security.sudo.extraRules = [{
    users = [ "wisp" ];
    commands = [{
      command = "${heliumThemePolicy}/bin/helium-theme-policy";
      options = [ "NOPASSWD" ];
    }];
  }];
}
