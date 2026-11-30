{ ... }:
{
  # Fortinet SSL-VPN through NetworkManager-openconnect (protocol "fortinet"):
  # NetworkManager-fortisslvpn is archived upstream and marked insecure
  # (CVE-2026-91839, local root). openfortivpn is the CLI fallback for SAML.
  flake.modules.nixos.fortisslvpn = { pkgs, ... }: {
    networking.networkmanager.plugins = [ pkgs.networkmanager-openconnect ];
    environment.systemPackages = [ pkgs.openfortivpn ];
  };
}
