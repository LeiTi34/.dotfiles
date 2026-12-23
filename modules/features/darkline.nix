{ config, inputs, lib, ... }:
{
  flake-file.inputs.darkline = {
    url = lib.mkDefault "github:anomalyco/darkline/v1.5.10";
    inputs.nixpkgs.follows = "nixpkgs-unstable";
  };

  # PDF reader and editor (app `darkline-desktop`, CLI `darkline`).
  flake.homeModules.darkline = { pkgs, ... }: {
    home.packages = [
      inputs.darkline.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  flake.modules.nixos.darkline = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.darkline
    ];
  };
}
