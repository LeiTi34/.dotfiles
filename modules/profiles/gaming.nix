{ config, ... }:
{
  flake.modules.nixos.profile-gaming = {
    imports = with config.flake.modules.nixos; [
      steam
      lutris
      heroic
      epic-games-launcher
      gamescope
      xpadneo
      prismlauncher
      sunshine
    ];
  };
}
