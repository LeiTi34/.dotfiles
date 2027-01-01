{ config, ... }:
{
  flake.modules.nixos.profile-development = {
    imports = with config.flake.modules.nixos; [
      neovim
      zed
      dev-toolchains
      blood
      direnv
      fnm
      opentofu
      netbird
      nix-cache
      jq
      forgejo-cli

      herdr
      opencode
      browse
      baku

      gh
      glab
    ];
  };
}
