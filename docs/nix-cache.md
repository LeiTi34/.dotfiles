# Binary caches

The `nix-cache` feature (in `profile-development`) sets where Nix gets
prebuilt packages from. Nix asks in this order:

1. ncro instance `public` (`localhost:8391`): `cache.nixos.org` and
   `nix-community.cachix.org`
2. ncro instance `hosts` (`localhost:8392`): the stores of the other hosts
3. build locally

- [harmonia](https://github.com/nix-community/harmonia) serves the host's
  whole store on port 5000 and signs it with the host's key. Nothing is
  uploaded or synced.
- [ncro](https://github.com/manic-systems/ncro) asks its caches in parallel
  and skips the ones that are offline. Nix itself would wait for more than a
  minute per command for a host that is off.

A host can use what another one built if both evaluate to the same store
path: same `flake.lock`, same settings for the package. So switch one host,
push, then switch the others while it is on. A build that is still running
can't be shared, and garbage collection removes old ones.

## Access

Everyone who reaches port 5000 can download any store path whose hash they
know, so no secrets belong in the store. NetBird accepts everything its access
policies allow on `wt0` before the NixOS firewall sees it, so its policy is
what limits the port: group `nix-cache` (the hosts) to itself, TCP 5000
(gitops repo).

The hosts trust each other: whatever one of them signs, the others install.

## Add a host

The signing key is created on the first start, in `/var/lib/nix-cache`. The
private half (`key`) stays there.

1. Rebuild the host with the feature.
2. Add the output of `cat /var/lib/nix-cache/key.pub` to `hostKeys` in
   `modules/features/nix-cache.nix`.
3. Add the host to the NetBird group `nix-cache`.
4. Rebuild all hosts.

## Troubleshooting

- Which caches answer: `journalctl -u 'ncro@*' -f`, or
  `curl -sI localhost:8392/<hash>.narinfo` (`X-Ncro-Upstream`).
- Another host's cache:
  `curl http://ltnx-leiale1.e4xo.org:5000/nix-cache-info`. A timeout means
  that NetBird blocks it or the host is off.
- A path another host just built isn't found: Nix remembers misses for an
  hour, `--option narinfo-cache-negative-ttl 0` asks again.
- Without ncro, for one command:
  `--option substituters https://cache.nixos.org`.
