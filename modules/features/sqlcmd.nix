{ config, ... }:
{
  flake.homeModules.sqlcmd = { pkgs, ... }: {
    home.packages = [ pkgs.sqlcmd ];
  };

  flake.modules.nixos.sqlcmd = {
    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.sqlcmd
    ];
  };
}
