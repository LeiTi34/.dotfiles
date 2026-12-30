{ config, lib, ... }:
let
  # Public halves of the SSH keys in the personal vault (items named after the
  # host), served by rbw's agent: docs/ssh.md.
  hostKeys = {
    LTNX-LeiAle1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAR4nC9CP0p+4HmoSoSe/AM0xyLTp1QPfW11WjRKJ4Ra";
    PCNX-LeiAle1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPj1rupXUHb1pF+V5QCyj/WpqSx9Cxone34dupkRPxV1";
  };
  aliases = {
    LTNX-LeiAle1 = "ltnx";
    PCNX-LeiAle1 = "pcnx";
  };
in
{
  flake.homeModules.openssh = { pkgs, ... }: {
    programs.ssh.settings = lib.mapAttrs (host: key: {
      # Host patterns match the name as typed.
      header = "Host ${host} ${lib.toLower host} ${aliases.${host}}";
      HostName = host;
      IdentityFile = "${pkgs.writeText "${host}.pub" key}";
      IdentitiesOnly = true;
    }) hostKeys;
  };

  flake.modules.nixos.openssh = nixos: {
    services.openssh = {
      enable = true;
      settings.X11Forwarding = true;
    };

    users.users.${config.profiles.primaryUser.name}.openssh.authorizedKeys.keys =
      lib.optional (hostKeys ? ${nixos.config.networking.hostName})
        hostKeys.${nixos.config.networking.hostName};

    home-manager.users.${config.profiles.primaryUser.name}.imports = [
      config.flake.homeModules.openssh
    ];
  };
}
