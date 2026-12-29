{ config, lib, ... }:
let
  version = "0.1.5";
  hash = "sha256-Mlw2JErFqaEcQieZr1emMxb5Q5uNVzkuez+WCJeaQ8Y=";
in
{
  # Switchblade: keyboard launcher. Not in nixpkgs; this wraps the release's .deb.
  flake.homeModules.switchblade =
    { pkgs, ... }:
    let
      switchblade = pkgs.stdenv.mkDerivation {
        pname = "switchblade";
        inherit version;
        src = pkgs.fetchurl {
          url = "https://github.com/anomalyco/switchblade/releases/download/v${version}/switchblade-${version}-linux-x64.deb";
          inherit hash;
        };
        nativeBuildInputs = [
          pkgs.dpkg
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        buildInputs = with pkgs; [
          stdenv.cc.cc.lib
          cairo
          libpng
          harfbuzz
          fontconfig
          freetype
          wayland
          libxkbcommon
          libxcb
        ];
        # Loaded with dlopen.
        runtimeDependencies = with pkgs; [
          vulkan-loader
          libglvnd
          dbus.lib
          librsvg
        ];
        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r usr/bin usr/share $out/
          runHook postInstall
        '';
        postFixup = ''
          wrapProgram $out/bin/switchblade --suffix PATH : ${
            lib.makeBinPath (
              with pkgs;
              [
                curl
                glib
                libnotify
                wl-clipboard
                wtype
                xdg-utils
              ]
            )
          }
        '';
        meta = {
          description = "Fast native keyboard launcher";
          homepage = "https://github.com/anomalyco/switchblade";
          license = lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          mainProgram = "switchblade";
        };
      };
    in
    {
      home.packages = [ switchblade ];
    };

  flake.modules.nixos.switchblade = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.switchblade
    ];
  };
}
