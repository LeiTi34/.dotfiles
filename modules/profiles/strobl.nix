{ config, ... }:
{
  flake.modules.nixos.profile-strobl = {
    imports = with config.flake.modules.nixos; [
      fortisslvpn
      sqlcmd
    ];
  };
}
