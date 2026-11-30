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
        (pkgs.symlinkJoin {
          name = "helium-${helium.version}";
          paths = [ helium ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/helium \
              --add-flags "--enable-features=WaylandWindowDecorations,AcceleratedVideoEncoder"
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
