{ config, ... }:
{
  flake.homeModules.epic-games-launcher = { pkgs, ... }: {
    home.packages = [ pkgs.epic-games-launcher ];
  };

  flake.modules.nixos.epic-games-launcher = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.epic-games-launcher
    ];
  };
}
