# Migration nixos-26.05 → nixos-26.11

Suivi des options/fonctionnalités retirées ou modifiées pendant le bump, et de ce qui reste à surveiller.

## Retiré / désactivé

| Option | Fichier | Raison | Perte réelle |
| --- | --- | --- | --- |
| `programs.dms-shell.enableSystemMonitoring` | `modules/desktops.nix` | Option supprimée upstream (dux-shell) | Aucune — intégré par défaut |
| `programs.dms-shell.enableVPN` | `modules/desktops.nix` | Option supprimée upstream (dux-shell) | Aucune — détecté au runtime |
| `programs.dms-shell.enableDynamicTheming` | `modules/desktops.nix` | Option supprimée upstream (dux-shell) | Aucune — intégré par défaut (matugen inclus) |
| `programs.dms-shell.enableAudioWavelength` | `modules/desktops.nix` | Option supprimée upstream (dux-shell) | Aucune — cava inclus par défaut |
| `programs.dms-shell.enableCalendarEvents` | `modules/desktops.nix` | Option supprimée upstream (dux-shell) | Aucune — à configurer dans les settings Dux Shell si besoin d'un backend calendrier |
| `environment.sessionVariables.QT_QPA_PLATFORMTHEME = "qt6ct"` (override manuel) | `modules/desktops.nix` | Entrait en conflit avec `qt.platformTheme = mkDefault "qt5ct"` fixé par `services.desktopManager.cosmic` | À vérifier visuellement — le défaut cosmic (`qt5ct`) pilote qt5ct ET qt6ct, mais pas testé en pratique depuis le retrait |
| `programs.fish.generateCompletions` (NixOS) | `modules/programs.nix` | Bug upstream : fish 4.9.3 n'a plus `tools/create_manpage_completions.py` | Autocomplétion fish générée depuis les man pages (CLI sans completions fish écrites à la main) |
| `programs.fish.generateCompletions` (home-manager) | `home/shell.nix` | Même bug, module home-manager | Idem |

## À surveiller / pas encore réglé

- **home-manager reste sur `release-26.05`** (`flake.nix`) — nixpkgs a dépassé home-manager, pas de branche `release-26.11` publiée pour l'instant. `home.enableNixpkgsReleaseCheck = false` coupe l'avertissement. **À repasser sur `release-26.11` dès que la branche existe upstream.**
- **`betterbird-nix` override manuel** (`modules/packages.nix`) — pinné en dur sur `153.8.0esr-bb14` avec src/hash en override parce que le flake upstream (`bootlegsorcery/betterbird-nix`) n'a pas suivi la sortie de Betterbird et pointe vers une archive 404. **À retirer dès que le flake upstream bump sa propre version** (sinon ça recassera à la prochaine sortie de Betterbird).
- **`programs.fish.generateCompletions = false`** (x2 ci-dessus) — **à réactiver** dès que nixpkgs/home-manager corrigent le chemin vers le script de génération de completions fish (suivre le changelog fish/nixpkgs).
- **Avertissements `stdenv.isLinux` / `stdenv.isDarwin` deprecated** — cosmétiques, viennent de nixpkgs lui-même ou d'inputs tiers (pas de notre code). Se résorberont avec le temps, rien à faire côté repo sauf si ça devient une erreur dure dans une future release.
- **Thème Qt** (`qt.platformTheme`) — pas encore vérifié en usage réel après le changement ci-dessus. Si le rendu Qt change visuellement, il faudra fixer `qt.platformTheme = lib.mkForce "qt5ct";` explicitement plutôt que de compter sur le défaut cosmic (plus robuste si un autre module change encore ce défaut).
