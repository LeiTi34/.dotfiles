{ config, inputs, lib, ... }:
{
  flake-file.inputs.rusty-teams = {
    url = lib.mkDefault "github:danieldaeschle/rusty-teams";
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  flake.homeModules.rusty-teams = { pkgs, ... }: {
    home.packages = [
      inputs.rusty-teams.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  flake.modules.nixos.rusty-teams = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.rusty-teams
    ];
  };
}
