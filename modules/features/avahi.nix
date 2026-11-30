{ ... }:
{
  # mDNS: resolve and announce <host>.local in the LAN.
  flake.modules.nixos.avahi = {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
        publish-domain = true;
        publish-workstation = true;
      };
    };
  };
}
