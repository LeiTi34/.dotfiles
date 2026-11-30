{ ... }:
{
  # WireGuard is built into NetworkManager; OpenVPN needs the plugin.
  flake.modules.nixos.openvpn = { pkgs, ... }: {
    networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
  };
}
