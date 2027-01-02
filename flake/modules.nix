# Extra system modules that used to be written inline in flake.nix.
{ config, pkgs, lib, inputs, zen-browser, ... }:
{
  imports = [
    inputs.obscura-vpn.nixosModules.default
    inputs.helium-browser.nixosModules.default
    inputs.mangowm.nixosModules.mango

    # driftwm : session de login (programs.driftwm) à côté d'Umbriel.
    inputs.driftwm.nixosModules.default

    # Stable chaotic.
    # Disabled while Chaotic's cache is rate limiting; builds fall back to source.
    #inputs.chaotic.nixosModules.nyx-cache
    inputs.chaotic.nixosModules.nyx-overlay
    inputs.chaotic.nixosModules.nyx-registry

    # For unstable chatoc branch.
    #inputs.chaotic.nixosModules.default
    inputs.artcraft.nixosModules.default
    inputs.codex-desktop-linux.nixosModules.default
    inputs.claude-desktop.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    inputs.waterfox.nixosModules.default
  ];

  services.obscura.enable = true;

  #inputs.OCCT.overlays.default
  #environment.systemPackages = [ claude-code ];

  programs.claude-desktop.enable = true;

  programs.codexDesktopLinux = {
    enable = true;
    # computerUseUi.enable = true;
    #remoteMobileControl.enable = true;
    #remoteControl.enable = true;
  };

  programs.artcraft = {
    enable = true;
    apps = [ "photocraft" "pdfcraft" ];
  };

  # If it works dude.
  #programs.dms-shell = {
  # enable = true;
  # package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # systemd.enable = false;

  # enableSystemMonitoring = true;
  # enableDynamicTheming = true;
  #};

  nixpkgs.overlays = [
    inputs.claude-code.overlays.default
    #inputs.grok-build-nix.overlays.default
    # Very stupid if it works.
    inputs.OCCT.overlays.default
    inputs.artcraft.overlays.default
    inputs.tidemail.overlays.default
    inputs.helium-browser.overlays.default
    # Provides pkgs.cachyosKernels.* (binary-cache friendly).
    inputs.nix-cachyos-kernel.overlays.pinned
    inputs.opera-flake.overlays.default
    inputs.hyprfm.overlays.default
    # Twintail launcher: pnpm deps need fetcherVersion 4 to build.
    (final: prev: {
      # 26.11 a bumpé pnpm dans nixpkgs, ce qui change la sortie de
      # fetchPnpmDeps même pour un code source identique : ce hash a dû
      # être recalculé.
      twintaillauncher = prev.twintaillauncher.overrideAttrs (new: old: {
        pnpmDeps = final.fetchPnpmDeps {
          inherit (new) pname version src;
          fetcherVersion = 4;
          hash = "sha256-lpqberANUFYlPKn83WeK2H5owlODjxEKxgU8aw1q6to=";
        };
      });
    })
    (final: prev: {
      # test_afalg needs AF_ALG kernel support, which the builder sandbox lacks.
      openssl_1_1 = prev.openssl_1_1.overrideAttrs (_: { doCheck = false; });
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        # Applied inside the unstable set so dependents (e.g. t3code) get it too.
        overlays = [
          (_: uprev:
            let
              # cargo-setup-hook forces every -sys crate onto system libraries (aws-lc,
              # zstd, oniguruma, libgit2, ...). These packages don't declare them, so
              # turn that mode off and let the crates build their bundled copies.
              bundled = pkg: pkg.overrideAttrs (_: { dontCargoUseSystemLibs = true; });
            in
            {
              codex = bundled uprev.codex;
              herdr-desktop = bundled uprev.herdr-desktop;
              concord-tui = bundled uprev.concord-tui;
              zapfast = (bundled uprev.zapfast).overrideAttrs (old: {
                # openssl-sys is needed on Linux but isn't declared. It also
                # builds OpenSSL from source, which needs perl.
                nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ uprev.pkg-config uprev.perl ];
                buildInputs = (old.buildInputs or [ ]) ++ [ uprev.openssl ];
                # Two of its own unit tests fail in the builder sandbox (file flush
                # timing out, settings not reaching disk). Skip them so the system builds.
                doCheck = false;
              });
            }
          )
        ];
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [
            "electron-40.10.5"
          ];
        };
      };
    })
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    substituters = [
      "https://cache.nixos.org"
      # Official nix-cachyos-kernel binary cache (upstream's own Hydra/Attic, see
      # docs/binary-cache.md in xddxdd/nix-cachyos-kernel). Keeps CachyOS and EAC
      # kernels from compiling locally, which also keeps the CPU cool during rebuilds.
      "https://cache.lantian.pub/lantian"
      #"https://cache.xinux.uz"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      # Seconday cache should not be main nor be even present to begin with.
      #"cache.xinux.uz:BXCrtqejFjWzWEB9YuGB7X2MV4ttBur1N8BkwQRdH+0=" # xinux
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam.enable = true;

  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "ko_KR.UTF-8/UTF-8"
  ];

  fonts = {
    enableDefaultPackages = true;
    fontDir.enable = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      nanum
      nanum-gothic-coding
    ];

    fontconfig.defaultFonts = {
      sansSerif = [
        "Noto Sans CJK KR"
        "NanumGothic"
      ];

      serif = [
        "Noto Serif CJK KR"
        "NanumMyeongjo"
      ];

      monospace = [
        "Noto Sans Mono CJK KR"
        "NanumGothicCoding"
      ];
    };
  };

  services.flatpak.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  programs.helium = {
    enable = true;
    flags = [ "--ozone-platform-hint=auto" ];
  };

  programs.waterfox = {
    enable = true;
    plasmaIntegration = true;
  };

  environment.systemPackages = [
    zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    # Winc code editor, built from source in ./winc.
    inputs.winc.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.rhun-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.default
    #inputs.tidemail.packages.${system}.default
    # The twintail flake hardcodes a stale pnpm hash, so override it here.
    # 26.11's pnpm bump changed fetchPnpmDeps output again, recomputed hash.
    # 26.11 also made cargoSetupHook force -sys crates (here aws-lc-sys) onto
    # system libs by default; nixpkgs' openssl isn't AWS-LC, so let it build
    # its bundled copy instead (same pattern as codex/herdr-desktop above).
    (inputs.twintail.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (new: old: {
      dontCargoUseSystemLibs = true;
      pnpmDeps = pkgs.fetchPnpmDeps {
        inherit (new) pname version src;
        fetcherVersion = 4;
        hash = "sha256-lpqberANUFYlPKn83WeK2H5owlODjxEKxgU8aw1q6to=";
      };
    }))
    #inputs.brave.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
