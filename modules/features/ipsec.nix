{ ... }:
{
  # IPsec through NetworkManager-libreswan. The plugin can't start pluto itself
  # on NixOS (nixpkgs patches it to $libreswan/libexec/{_stackmanager,pluto},
  # which don't exist in libreswan 5.4); with pluto already running
  # (ipsec.service) it skips that step.
  flake.modules.nixos.ipsec = { pkgs, ... }: {
    networking.networkmanager.plugins = [ pkgs.networkmanager-libreswan ];
    services.libreswan = {
      enable = true;
      # Libreswan 5 drops IKEv1 by default; FortiGate dial-up uses it.
      configSetup = "ikev1-policy=accept";
    };
  };
}
