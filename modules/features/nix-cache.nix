{ inputs, lib, ... }:
let
  # Public halves of the hosts' signing keys (/var/lib/nix-cache/key.pub). A
  # host is only used as a cache once its key is here: docs/nix-cache.md.
  hostKeys = {
    LTNX-LeiAle1 = "LTNX-LeiAle1-1:96IdNdTHezQBIKxbv6vuc/CScTiN/H7eA+jjfmIyLYA=";
    PCNX-LeiAle1 = "PCNX-LeiAle1-1:He8iNClfa3R+08tcOMQ6gTiDwbLu2L4VP4kSv/WdE7s=";
    TR = "TR-1:bOMb0RcBXpe0tkmSNt8dcW84ONLSRAoqdo23RBeM/jA=";
  };

  harmoniaPort = 5000;
  publicPort = 8391;
  hostsPort = 8392;
in
{
  flake-file.inputs.ncro = {
    url = lib.mkDefault "github:manic-systems/ncro/v2.5.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # The hosts serve their stores to each other over NetBird (harmonia) and
  # reach all binary caches through ncro, which skips hosts that are offline.
  flake.modules.nixos.nix-cache =
    { config, ... }:
    let
      otherHosts = removeAttrs hostKeys [ config.networking.hostName ];
      keyDir = "/var/lib/nix-cache";
    in
    {
      imports = [ inputs.ncro.nixosModules.ncro ];

      services.harmonia.cache = {
        enable = true;
        signKeyPaths = [ "${keyDir}/key" ];
        settings.bind = "[::]:${toString harmoniaPort}";
      };
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ harmoniaPort ];

      systemd.services.nix-cache-key = {
        description = "Create the signing key of this host's binary cache";
        wantedBy = [ "multi-user.target" ];
        requiredBy = [ "harmonia.service" ];
        before = [ "harmonia.service" ];
        unitConfig.ConditionPathExists = "!${keyDir}/key";
        path = [ config.nix.package ];
        serviceConfig = {
          Type = "oneshot";
          StateDirectory = "nix-cache";
          UMask = "0077";
        };
        script = ''
          cd ${keyDir}
          nix --extra-experimental-features nix-command \
            key generate-secret --key-name ${config.networking.hostName}-1 > key.tmp
          nix --extra-experimental-features nix-command \
            key convert-secret-to-public < key.tmp > key.pub
          chmod 644 key.pub
          mv key.tmp key
        '';
      };

      services.ncro = {
        enable = true;
        instances = {
          public = {
            port = publicPort;
            settings.upstreams = [
              {
                url = "https://cache.nixos.org";
                public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
              }
              {
                url = "https://nix-community.cachix.org";
                public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
                on_unavailable = "skip";
              }
            ];
          };
        }
        // lib.optionalAttrs (otherHosts != { }) {
          hosts = {
            port = hostsPort;
            settings = {
              # Nix asks caches in the order of their priority: after `public`.
              server.cache_priority = 50;
              upstreams = lib.mapAttrsToList (host: key: {
                # The full name: a short one can resolve to an address in the
                # local network, where the port is closed.
                url = "http://${lib.toLower host}.e4xo.org:${toString harmoniaPort}";
                public_key = key;
                on_unavailable = "skip";
                narinfo_timeout = "3s";
                # Through ncro, every download waits for narinfo_timeout while
                # another host is offline.
                nar_url_mode = "to_upstream";
              }) otherHosts;
            };
          };
        };
      };

      nix.settings = {
        # Without the default https://cache.nixos.org, which ncro covers.
        substituters = lib.mkForce (
          [ "http://localhost:${toString publicPort}" ]
          ++ lib.optional (otherHosts != { }) "http://localhost:${toString hostsPort}"
        );
        # Nix remembers for weeks that a host has a path. If the host is
        # offline by then, build the path instead of failing.
        fallback = true;
        connect-timeout = 5;
      };
    };
}
