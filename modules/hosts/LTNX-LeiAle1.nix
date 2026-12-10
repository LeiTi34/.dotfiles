{ config, ... }:
{
  configurations.nixos."LTNX-LeiAle1" = {
    system = "x86_64-linux";
    # Host-specific settings: modules/hosts/LTNX-LeiAle1/*.nix
    module = {
      imports = with config.flake.modules.nixos; [
        profile-default
        profile-development
        profile-work
        profile-strobl
        profile-polo
        azure-functions
        laptop
        secure-boot
        measured-boot
        bluetooth
        snapper
        android
        headsetcontrol
        hyprmoncfg
        openvpn
        fonts-extra
        xdg-user-dirs
        thunderbird
        spellcheck
        gimp
        feh
        rustdesk
        postman
        azure-cli
        azd
        colmena
        btdu
        rsync
        net-tools
        traceroute
        whois
      ];
    };
  };
}
