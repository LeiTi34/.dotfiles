{ config, inputs, ... }:
{
  flake.homeModules.dev-toolchains = { pkgs, ... }: {
    home.packages = with pkgs; [
      # nixpkgs-unstable builds devenv's bundled Nix 2.35 against libgit2 2.0,
      # which it doesn't support (docs/todo.md).
      inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.devenv
      gnumake
      gcc
      go
      cargo
      nodejs
      pnpm
      php
      php84Packages.composer
      python3
      zig
      uv
    ];
  };

  flake.modules.nixos.dev-toolchains = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.dev-toolchains
    ];
  };
}
