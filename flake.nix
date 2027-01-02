{
  description = "wisp nixos";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    obscura-vpn.url = "path:./obscura-vpn";
    winc.url = "path:./winc";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    
    # The bad bad browser
    opera-flake = {
      url = "github:yisuidenghua/opera-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tidemail = {
      url = "github:allisonhere/tidemail";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprfm = {
      url = "github:soyeb-jim285/hyprfm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #grok-build-nix = {
    # url = "github:gesop0n/grok-build-nix";
    # inputs.nixpkgs.follows = "nixpkgs";
    #};

    beer = {
      url = "git+https://git.notashelf.dev/notashelf/beer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waterfox = {
      url = "github:KY0000l/waterfox-Nixos-Nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    artcraft = {
      url = "github:devitek/artcraft-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    betterbird-nix = {
      url = "github:bootlegsorcery/betterbird-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #twintail nixos flake since WuWa is now absolute dogshit on steam since the Launcher update.
    twintail = {
      url = "github:Yuna404/TwintailFlake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    #Disabled since Brave is back to nixpkgs.
    #brave = {
    #  url = "git+https://codeberg.org/buckley310/brave-browser-nix?ref=main";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};

    # Dux shell, previously dank shell.
    #dms = {
    # url = "github:duxlabs-dev/dux-shell";
    # inputs.nixpkgs.follows = "nixpkgs";
    #};
    
    herdr-nix = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ai-usagebar
    ai-usagebar = {
      url = "github:akitaonrails/ai-usagebar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # noctalia-greeter
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # noctalia-shell : nixpkgs épingle le dernier tag (v5.6.0), mais le repo a
    # des commits post-tag non encore versionnés. On suit main directement
    # pour le bleeding edge.
    noctalia-shell = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Luciole : gestionnaire de fichiers Wayland de Noctalia.
    # Exige wayland-protocols >= 1.49, absent de nixos-26.11 : on suit unstable.
    luciole = {
      url = "git+https://github.com/noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Amane
    amane = {
      url = "github:MystiaFin/amane";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # occt
    OCCT = {
      url = "github:Daaboulex/OCCT-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    # !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    #linux-wallpaper-engine = {
    # url = "github:jagrat7/linux-wallpaper-engine";
    #};
    
    simple-wallpaper-engine = {
      url = "github:Maxnights/simple-linux-wallpaperengine-gui";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        #home-manager.follows = "home-manager";
      };
    };
    
    # Adding mangowm as a flake rather than from nixpkgs
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    home-manager = {
      url = "github:nix-community/home-manager?ref=release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    # Ratty : terminal GPU avec module Home Manager (programs.ratty).
    ratty = {
      url = "github:orhun/ratty";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # driftwm : compositeur Wayland en canvas infini, module Home Manager
    # (wayland.windowManager.driftwm) utilisé par home/driftwm.nix.
    driftwm = {
      url = "github:malbiruk/driftwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  
    # split-monitor-workspaces : workspaces séparés par écran pour Hyprland (plugin Lua).
    # Pas de flake.nix utilisé : le dépôt est copié tel quel dans ~/.config/hypr/plugins.
    split-monitor-workspaces = {
      url = "github:zjeffer/split-monitor-workspaces";
      flake = false;
    };

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    
    
    quickemu.url = "https://flakehub.com/f/quickemu-project/quickemu/4.9.9";

    helium-browser = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rhun-nix = {
      url = "github:michnicki/rhun-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Codex slop.
    codex-desktop-linux = {
      url = "github:ilysenko/codex-desktop-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Claude slop.
    claude-desktop = {
      url = "github:nmcbride/claude-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # CachyOS kernels, including the experimental EAC-compatible one.
    # Don't override its nixpkgs input, per upstream docs.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  outputs = inputs@{ self, nixpkgs, ... }:
  {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit inputs;
        nixpkgs-unstable = inputs.nixpkgs-unstable;
        zen-browser = inputs.zen-browser;
      };

      modules = [
        ./hardware-configuration.nix
        ./configuration.nix
        ./flake/modules.nix
        #inputs.brave.nixosModules.default
      ];
    };
  };
}
