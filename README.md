# .dotfiles

Config for my workstations: a NixOS flake with Home Manager for the NixOS
machines, and the dotfiles themselves in stow layout, which the Arch machine
stows and the NixOS machines link through Home Manager. The servers live in a
separate repo (`gitops`). Public remote: `https://github.com/LeiTi34/.dotfiles`

| Host | Machine | Notes |
|---|---|---|
| LTNX-LeiAle1 | HP EliteBook laptop | Secure Boot, TPM2 + PIN unlock, hibernation |
| PCNX-LeiAle1 | desktop, NVIDIA | |
| TR | desktop, Threadripper, AMD GPU | GNOME with GDM, gaming, Secure Boot, second boot entry for Easy Anti-Cheat |

## Layout

```
flake.nix               # generated from the flake-file.inputs in modules/
flake.lock
modules/                # flake-parts modules, all imported via import-tree
  flake-file.nix        # core inputs (nixpkgs, home-manager)
  configurations/nixos.nix  # configurations.nixos.<host> → nixosConfigurations
  features/<name>.nix   # one program or topic: flake.modules.nixos.<name>
                        # (+ flake.homeModules.<name> for the Home Manager part)
  profiles/<name>.nix   # a set of features: flake.modules.nixos.profile-<name>
                        # (default, development, gaming, work, strobl, polo)
  users/alex.nix        # the primary user and the Home Manager config shared
                        # by all hosts (profiles.primaryUser)
  hosts/<host>.nix      # host = profiles + its own features
  hosts/<host>/*.nix    # only what belongs to this one machine (hardware, boot,
                        # printers, ...), added to configurations.nixos.<host>.module
configs/<app>/          # dotfiles of one program, laid out like $HOME (a stow
                        # package: nvim, zsh, hyprland, alacritty, opencode, ...)
arch, install, clean-env  # (un)stow the configs/ packages on Arch ($STOW_FOLDERS)
docs/                   # documentation
```

## Common tasks

- Apply on the current host: `nixos-rebuild switch --flake .#<host> --sudo`.
- Add a program: a feature in `modules/features/`, listed in the host or in
  a profile in `modules/profiles/`.
- Change flake inputs: edit `flake-file.inputs` (in the feature or
  `modules/flake-file.nix`), then `nix run '.#write-flake'` and
  `nix flake lock`. Update everything: `nix flake update`; the inputs and
  packages pinned in the code are listed in the
  [update skill](.opencode/skills/update/SKILL.md).
- Validate: `nix flake check --no-build`.
- Arch machine: `./arch` stows the folders in `$STOW_FOLDERS`.
- Machine still linked to the old `<app>/` paths: [configs-migration](docs/configs-migration.md).
- Commits: `<type>(<scope>): <subject>` ([AGENTS.md](AGENTS.md#commit-messages)).

## Documentation

| Doc | Contents |
|---|---|
| [docs/secure-boot.md](docs/secure-boot.md) | Secure Boot with lanzaboote and sbctl, fwupd under Secure Boot |
| [docs/eac.md](docs/eac.md) | Easy Anti-Cheat (Fortnite): the EAC boot entry, its setup and limits |
| [docs/power.md](docs/power.md) | laptop sleep policy: lid, dock, low battery, hibernate |
| [docs/netbird.md](docs/netbird.md) | NetBird client: login, home LAN and DNS, AI gateway key |
| [docs/nix-cache.md](docs/nix-cache.md) | binary caches: ncro, the hosts as caches for each other |
| [docs/vpn.md](docs/vpn.md) | NetworkManager VPN plugins: OpenVPN, Fortinet SSL-VPN, IPsec |
| [docs/ssh.md](docs/ssh.md) | SSH between the hosts: per-host keys in the vault |
| [docs/opencode.md](docs/opencode.md) | OpenCode: private providers and their API keys |
| [docs/configs-migration.md](docs/configs-migration.md) | migrating a machine to the `configs/` layout |
| [docs/todo.md](docs/todo.md) | open tasks |
| [docs/attic/](docs/attic/) | configs from Arch that aren't ported (yet) |
