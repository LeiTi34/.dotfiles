{ config, lib, ... }:
let
  version = "0.7.5";
  hash = "sha256-b7J3694nwkVGRaY+aM6Tp6fn3oJ2bkyYzzW8WhmjKsU=";
in
{
  # Baku: headless Blender for agents (CLI `ba`, MCP server `ba mcp`). It embeds
  # its own patched Blender (lib/libbaku.so), so nixpkgs' blender can't stand in
  # and there is no source build; this wraps the release tarball.
  flake.homeModules.baku =
    { pkgs, ... }:
    let
      baku = pkgs.stdenv.mkDerivation {
        pname = "baku";
        inherit version;
        src = pkgs.fetchurl {
          url = "https://github.com/anomalyco/baku/releases/download/v${version}/baku-${version}-linux-x64.tar.zst";
          inherit hash;
        };
        nativeBuildInputs = [
          pkgs.zstd
          pkgs.autoPatchelfHook
          pkgs.addDriverRunpath
        ];
        buildInputs = with pkgs; [
          stdenv.cc.cc.lib
          libx11
          libxext
          libxt
          libsm
          libice
          libGL
          libglvnd
          vulkan-loader
          # the bundled SDL3
          libdrm
          libxcursor
          libxfixes
          libxi
          libxrandr
          alsa-lib
          libjack2
          libpulseaudio
        ];
        # Only loaded for CUDA/HIP/oneAPI denoising, GLES1 and Steam.
        autoPatchelfIgnoreMissingDeps = [
          "libcuda.so.1"
          "libamdhip64.so.7"
          "libze_loader.so.1"
          "libGLES_CM.so.1"
          "libsteam_api.so"
        ];
        runtimeDependencies = [
          pkgs.vulkan-loader
          pkgs.libglvnd
        ];
        dontStrip = true;
        # `ba` finds ba-daemon and lib/ relative to its resolved path, so a
        # symlink in bin/ is enough. The bundled Vulkan loader doesn't search
        # /run/opengl-driver for drivers and finds no GPU; nixpkgs' is used instead.
        installPhase = ''
          runHook preInstall
          mkdir -p $out/share/baku $out/bin
          cp -a bin lib skills LICENSE $out/share/baku/
          rm $out/share/baku/lib/lib/libvulkan.so*
          ln -s $out/share/baku/bin/ba $out/bin/ba
          runHook postInstall
        '';
        postFixup = ''
          for f in $out/share/baku/lib/libbaku.so $out/share/baku/lib/lib/*.so.*; do
            [ -L "$f" ] || addDriverRunpath "$f"
          done
        '';
        meta = {
          description = "Agent-first headless Blender";
          homepage = "https://github.com/anomalyco/baku";
          license = lib.licenses.gpl3Only;
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          mainProgram = "ba";
        };
      };
    in
    {
      home.packages = [ baku ];

      # The MCP server is configured in configs/opencode (`mcp.servers.baku`).
      xdg.configFile."opencode/skills/baku".source = "${baku}/share/baku/skills/baku";
    };

  flake.modules.nixos.baku = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.baku
    ];
  };
}
