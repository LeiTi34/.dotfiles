{ config, lib, ... }:
let
  version = "1.9.2";
  hash = "sha256-qa93hrJLK0jGo2lUvO54MteQ3eZHchI27ima7EM+zqc=";
in
{
  # PDF reader and editor (app `darkline-desktop`, CLI `darkline`). Not in
  # nixpkgs; this wraps the release's binaries, as the source build is slow.
  # Libraries and wrapper follow upstream's packaging/nix/package.nix.
  flake.homeModules.darkline =
    { pkgs, ... }:
    let
      darkline = pkgs.stdenv.mkDerivation {
        pname = "darkline";
        inherit version;
        src = pkgs.fetchurl {
          url = "https://github.com/anomalyco/darkline/releases/download/v${version}/darkline-${version}-linux-x64.tar.gz";
          inherit hash;
        };
        sourceRoot = ".";
        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        # Loaded with dlopen.
        runtimeDependencies = map lib.getLib (
          with pkgs;
          [
            alsa-lib
            fontconfig
            freetype
            gst_all_1.gstreamer
            gst_all_1.gst-plugins-base
            icu
            libpulseaudio
            libx11
            libxcb
            libxkbcommon
            sane-backends
            vulkan-loader
            wayland
          ]
        );
        installPhase = ''
          runHook preInstall
          install -Dm755 darkline darkline-desktop -t $out/bin
          install -Dm644 anomaly.darkline.desktop -t $out/share/applications
          cp -r icons $out/share/icons
          runHook postInstall
        '';
        # Release builds look for updates by themselves.
        postFixup = ''
          wrapProgram $out/bin/darkline-desktop \
            --set READER_DISABLE_UPDATES 1 \
            --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${
              lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" (
                with pkgs.gst_all_1;
                [
                  gstreamer
                  gst-plugins-base
                  gst-plugins-good
                  gst-libav
                ]
              )
            } \
            --suffix PATH : ${lib.makeBinPath [ pkgs.xdg-utils ]}
        '';
        meta = {
          description = "Native PDF reader with tabs, search, OCR, page editing and forms";
          homepage = "https://anoma.ly/darkline";
          license = with lib.licenses; [
            mit
            asl20
          ];
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          mainProgram = "darkline-desktop";
        };
      };
    in
    {
      home.packages = [ darkline ];
    };

  flake.modules.nixos.darkline = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.darkline
    ];
  };
}
