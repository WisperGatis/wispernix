{
  description = "Winc code editor (DEEIX-AI/Winc) packaged from source for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      lib = pkgs.lib;

      version = "0.4.1-nightly.3";

      src = pkgs.fetchFromGitHub {
        owner = "DEEIX-AI";
        repo = "Winc";
        # Tag v0.4.1-nightly.3 (peeled commit). Bump rev + hash together.
        rev = "6d65284ed5c7c180bc26013a0939e54765f0ff81";
        hash = "sha256-tPBzl+e1dbpD3KyE2CNtxjbqWVvBczq/tZc22GdGDyA=";
      };

      # Libraries winit loads with dlopen at runtime (Wayland and X11).
      runtimeLibs = with pkgs; [
        wayland
        libxkbcommon
        libx11
        libxcursor
        libxi
        libxrandr
        libxcb
        fontconfig
        freetype
      ];

      winc = pkgs.rustPlatform.buildRustPackage {
        pname = "winc";
        inherit version src;

        cargoLock.lockFile = "${src}/Cargo.lock";

        # Build the editor and its terminal helper; the other workspace crates are libraries.
        cargoBuildFlags = [
          "-p"
          "winc"
          "-p"
          "winc-pty"
        ];
        # The workspace test suite is run upstream on macOS/Linux with `cargo xtask test`.
        doCheck = false;

        nativeBuildInputs = [
          pkgs.pkg-config
          pkgs.makeWrapper
        ];
        buildInputs = runtimeLibs;

        postInstall = ''
          install -Dm644 ${src}/release/linux/winc.desktop \
            -t $out/share/applications
          install -Dm644 ${src}/release/linux/winc-url-handler.desktop \
            -t $out/share/applications
          install -Dm644 ${src}/release/linux/winc.xml \
            $out/share/mime/packages/winc.xml
          install -Dm644 ${src}/crates/winc-app/assets/icon.svg \
            $out/share/icons/hicolor/scalable/apps/winc.svg
          install -Dm644 ${src}/LICENSE ${src}/NOTICE -t $out/share/licenses/winc
        '';

        # winit loads Wayland and X11 libraries with dlopen, so they are not in the RUNPATH.
        postFixup = ''
          wrapProgram $out/bin/winc \
            --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
        '';

        meta = {
          description = "A lighter, faster desktop code editor";
          homepage = "https://winc.si";
          license = lib.licenses.gpl3Plus;
          mainProgram = "winc";
          platforms = [ "x86_64-linux" ];
        };
      };
    in
    {
      packages.${system} = {
        default = winc;
        inherit winc;
      };

      overlays.default = final: prev: {
        winc = self.packages.${final.stdenv.hostPlatform.system}.winc;
      };

      checks.${system}.build = winc;
    };
}
