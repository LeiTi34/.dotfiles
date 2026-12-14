{ config, inputs, lib, ... }:
{
  flake-file.inputs.helium-browser = {
    url = lib.mkDefault "github:schembriaiden/helium-browser-nix-flake";
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  flake.homeModules.helium-browser = { pkgs, ... }:
    let
      helium = inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      home.packages = [
        # Chromium only honours the last --enable-features; the upstream wrapper
        # already passes WaylandWindowDecorations, so it is repeated here.
        # The bundled Vulkan loader only searches XDG_DATA_DIRS and /usr/share
        # for drivers; without /run/opengl-driver/share it finds only
        # SwiftShader, and WebGPU runs in software.
        # AcceleratedVideoEncoder (VA-API encoding) is left out: on the Arc
        # 140V (xe) the encoded WebRTC stream lacks the crop to the visible
        # size, and receivers see a green bar under the camera image
        # (docs/todo.md).
        (pkgs.symlinkJoin {
          name = "helium-${helium.version}";
          paths = [ helium ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/helium \
              --suffix XDG_DATA_DIRS : /run/opengl-driver/share \
              --add-flags "--enable-features=WaylandWindowDecorations,Vulkan,DefaultANGLEVulkan"
          '';
        })
      ];
    };

  flake.modules.nixos.helium-browser = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.helium-browser
    ];
  };
}
