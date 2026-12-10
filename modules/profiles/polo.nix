{ config, ... }:
{
  flake.modules.nixos.profile-polo = {
    imports = with config.flake.modules.nixos; [
      ipsec
    ];
  };
}
