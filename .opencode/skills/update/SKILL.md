---
name: update
description: Update the ~/.dotfiles NixOS flake and everything pinned in it. Covers flake inputs (`nix flake update`), inputs pinned to a release tag (opencode, lanzaboote), packages with a hand-pinned version and hash (azd, browse, darkline, hyprmoncfg, phosphor-icons, opencode's node_modules), packages taken from nixpkgs-unstable, the nixos-YY.MM release bump and the nvim plugin lockfile. Use whenever the user asks to update, upgrade or bump something in this repo, refresh flake.lock, or check for new releases.
---

# Updating the dotfiles

Read `AGENTS.md` and the docs of the areas you touch first; the rules there
(commits, validation, no switching, no secrets) apply. Start from a clean
working copy (`jj st`).

Every place that pins a version is listed below. If you find one that isn't,
add it here in the same change.

## 1. Flake inputs

Inputs are declared next to the feature that uses them
(`flake-file.inputs.<name>` in `modules/features/<name>.nix`), the core ones
in `modules/flake-file.nix`. `flake.nix` is generated from them.

| Input | Tracks | Declared in |
|---|---|---|
| `nixpkgs` | branch `nixos-26.11` (system) | `modules/flake-file.nix` |
| `nixpkgs-unstable` | branch `nixos-unstable` (Home Manager, apps) | `modules/flake-file.nix` |
| `home-manager`, `flake-parts`, `flake-file`, `import-tree` | default branch | `modules/flake-file.nix` |
| `dank-material-shell` | branch `stable` | `modules/features/dms.nix` |
| `zen-browser`, `helium-browser`, `herdr`, `rusty-teams` | default branch | `modules/features/<name>.nix` |
| `smartbulb` | default branch, private SSH repo | `modules/features/smart-bulb.nix` |
| `lanzaboote` | **release tag** | `modules/features/secure-boot.nix` |
| `opencode` | **release tag** | `modules/features/opencode.nix` |
| `ncro` | **release tag** | `modules/features/nix-cache.nix` |
| `eacnix` | **commit** | `modules/features/eac.nix` |

Branch inputs:

```sh
nix flake update                     # all inputs
nix flake update nixpkgs-unstable    # one input
```

- `smartbulb` is fetched over SSH with the user's agent; if that fails,
  update the other inputs by name instead of working around it.
- A full update is a commit of its own: `chore(flake): update inputs`, only
  `flake.lock`. The body names notable changes (kernel, lanzaboote, Hyprland,
  DMS major versions) and anything held back and why.
- Compare the old and new revisions with
  `nix flake metadata --json . | jq '.locks.nodes.<input>.locked'` or
  `jj diff flake.lock`.

Tag inputs aren't moved by `nix flake update`. To bump one:

1. Check releases and read the notes:
   `gh release list -R anomalyco/opencode --exclude-pre-releases -L 5`
   (stay on `v2.*`; `cli-rs-*` tags are a different product),
   `gh release list -R nix-community/lanzaboote -L 3`,
   `gh release list -R manic-systems/ncro -L 3`.
2. Change the tag in the feature's `url`.
3. `nix run '.#write-flake'`, then `nix flake update <input>`.
4. opencode: also refresh the node_modules hash (section 2).
5. Commit feature, `flake.nix` and `flake.lock` together:
   `chore(opencode): update to v2.4.6`.

`eacnix` provides the kernel, shim and GRUB of TR's EAC boot (`docs/eac.md`),
so it is pinned to a commit: read the diff before bumping it
(`https://github.com/rehmano/eacnix/compare/<old>...<new>`; downloads only
from Fedora and Epic), change the rev in the `url`, then steps 3 and 5.

### Holding an input back

If an update breaks a package (not in the cache and failing to build, a
regression), lock that input at the last good revision without changing its
`url`, and say so in the commit body:

```sh
nix flake lock --override-input nixpkgs-unstable github:NixOS/nixpkgs/<rev>
```

The next `nix flake update` moves it again. If it must stay pinned across
updates, put the rev in the `url` with a comment, and add an entry to
`docs/todo.md` saying when to remove it.

### New NixOS release (`nixos-YY.MM`, May and November)

A separate change, `chore(flake): move the system nixpkgs to nixos-YY.MM`:

- the `nixpkgs.url` in `modules/flake-file.nix`, then `write-flake` and
  `nix flake update nixpkgs`;
- every mention of the old release: `rg -n '26\.11'` (AGENTS.md, the comment
  in `modules/features/home-manager.nix`);
- fix renamed or removed options from the release notes; the commit body
  lists them. Never change `system.stateVersion` or `home.stateVersion`.

## 2. Hand-pinned packages (version + hash in the code)

| Package | File | Hosts | Source |
|---|---|---|---|
| azd | `modules/features/azd.nix` | LTNX-LeiAle1 | GitHub release binary (`fetchurl`) |
| browse | `modules/features/browse.nix` | development profile | npm `@opencode/browse-linux-x64` (`fetchurl`) |
| baku | `modules/features/baku.nix` | development profile | GitHub release tarball (`fetchurl`) |
| switchblade | `modules/features/switchblade.nix` | default profile | GitHub release `.deb` (`fetchurl`) |
| darkline | `modules/features/darkline.nix` | default profile | GitHub release tarball (`fetchurl`); compare the libraries with upstream's `packaging/nix/package.nix` |
| hyprmoncfg | `modules/features/hyprmoncfg.nix` | LTNX-LeiAle1 | GitHub tag (`fetchFromGitHub` + `vendorHash`) |
| phosphor-icons | `modules/features/fonts-extra.nix` | LTNX-LeiAle1 | npm `@phosphor-icons/web` (`fetchzip`, version in two places) |
| opencode node_modules | `modules/features/opencode.nix` | development profile | `hash` in the `node_modules` override |

Latest versions:

```sh
gh release list -R Azure/azure-dev --exclude-pre-releases -L 30 | grep -m1 azure-dev-cli_
curl -s https://registry.npmjs.org/@opencode/browse-linux-x64/latest | jq -r .version
gh release list -R anomalyco/baku --exclude-pre-releases -L 1
gh release list -R anomalyco/switchblade --exclude-pre-releases -L 1
gh release list -R anomalyco/darkline --exclude-pre-releases -L 3   # ios-beta-* tags are the iOS app
gh release list -R crmne/hyprmoncfg -L 1
curl -s https://registry.npmjs.org/@phosphor-icons/web/latest | jq -r .version
```

Hashes of the new source (`fetchurl` without, `fetchzip`/`fetchFromGitHub`
with `--unpack`):

```sh
nix store prefetch-file --json '<url>' | jq -r .hash
nix store prefetch-file --json --unpack '<url>' | jq -r .hash
# fetchFromGitHub: https://github.com/<owner>/<repo>/archive/refs/tags/<tag>.tar.gz
```

Hashes that depend on the build (hyprmoncfg's `vendorHash`, opencode's
node_modules `hash`): set them to `lib.fakeHash`, build, and take the `got:`
hash from the error. opencode-desktop's Cargo git hashes fail the same way
if upstream's `nix/hashes.json` is stale; then override `desktopHashes` of
`opencode-desktop` with that file's `desktop` set and the `got:` hash in
`cargoGit`, under the `<repo>#<rev>` key from `packages/desktop/Cargo.lock`. Build a single package without the whole system:

```sh
nix build --no-link -L --impure --expr '
  let c = (builtins.getFlake (toString ./.)).nixosConfigurations.<host>.config;
  in builtins.filter (p: (p.pname or "") == "<pname>") c.home-manager.users.alex.home.packages'
```

For opencode's node_modules wrap the list in `map (p: p.node_modules)`; for
phosphor-icons filter `c.fonts.packages`. Use a host that has the package
(table above).

- opencode's node_modules hash also changes when bun in nixpkgs-unstable
  changes, so after every `nixpkgs-unstable` update build opencode and fix the
  hash if needed (that fix goes into the `chore(flake)` commit, scope
  `opencode` if separate).
- Check whether nixpkgs has caught up and the custom package can go:
  `nix eval --impure --raw --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.<pkg>.version'`
  (hyprmoncfg and azd are custom only because nixpkgs lags or lacks them).
- One commit per package: `chore(azd): update to 1.40.1`.

## 3. Packages from nixpkgs-unstable on the stable system

These follow `nixpkgs-unstable` and update with it; check that the reason
still holds when updating:

- `netbird` (`modules/features/netbird.nix`): package and NixOS module from
  unstable, because the client follows the server's NetBird release (the
  server is in the `gitops` repo). Compare with the server version.
- `qtile` (`modules/features/qtile.nix`): package from unstable.
- All of Home Manager (`modules/features/home-manager.nix`: `pkgsPath` and
  `lib` from unstable).

## 4. Workarounds to recheck

Upstream fixes can make these obsolete or break them; the build fails loudly
for the `--replace-fail` and `assert` ones:

- `modules/features/opencode.nix`: `inputs.nixpkgs.follows` (bun version),
  the node_modules hash (upstream `nix/hashes.json` can lag),
  `OPENCODE_CHANNEL` / `OPENCODE_RUNE_SERVICE_FILE`, the `host.ts` patch, the
  desktop's Zig build timeout, `AWS_LC_SYS_USE_SYSTEM` and the i18n path
  (depends on the cargo version).
- `modules/features/secure-boot.nix`: own fwupd-efi signing
  (`docs/todo.md`, "lanzaboote fwupd integration").
- `modules/features/helium-browser.nix`: wrapper flags and Vulkan path.
- `modules/features/fortisslvpn.nix` / `docs/todo.md` "Fortinet VPN as a
  private connection": recheck when NetworkManager-openconnect updates.
- Other entries in `docs/todo.md` that wait for an upstream release.

## 5. Not managed by Nix

- **nvim plugins**: lazy.nvim with the committed lockfile
  `configs/nvim/.config/nvim/lazy-lock.json` (the nvim config is linked out of
  store, so this is live and shared with the Arch machine). Update with
  `nvim --headless "+Lazy! sync" +qa`, review `jj diff`, commit
  `chore(nvim): update plugins`. Pinned branches/tags in
  `configs/nvim/.config/nvim/lua/plugins.lua`: `fidget.nvim` tag `legacy`,
  `neo-tree.nvim` branch `v3.x`, `nvim-treesitter` and
  `nvim-treesitter-textobjects` branch `main`. Mason tools and treesitter
  parsers aren't pinned (`:MasonUpdate`, `:TSUpdate`, done by the user).
- Runtime state, never committed: opencode plugins (`package.json`,
  `bun.lock`), fnm's Node versions. browse's self-update is disabled
  (`OPENCODE_BROWSER_AUTO_UPDATE=off`); it only updates through section 2.
- Firmware (`fwupdmgr`) is not part of this; see `docs/secure-boot.md`.

## 6. Validate

```sh
nix flake check --no-build
nix build --no-link --print-out-paths '.#nixosConfigurations.<host>.config.system.build.toplevel'
nix store diff-closures /run/current-system <new-toplevel>   # current host
```

- Build at least the current host (`hostname`); after a full update, all
  three (LTNX-LeiAle1, PCNX-LeiAle1, TR) if time allows, otherwise say which
  ones weren't built. Watch for large local builds (a package missing from
  the binary cache); if one fails, hold the input back (section 1).
- Summarise version changes from `diff-closures` for the user (kernel,
  Hyprland, DMS, browsers, opencode).
- Kernel, initrd or lanzaboote changes: tell the user to use `boot` instead
  of `switch`, that the previous generation stays in the boot menu, and for
  LTNX-LeiAle1 (measured boot, TPM2 + PIN) to reboot between two consecutive
  bootloader updates.

## 7. Finish

Atomic commits as above (`chore(flake)`, `chore(<feature>)`,
`chore(nvim)`), checking each diff for secrets. Don't switch the system.
Print for the user:

```sh
nixos-rebuild switch --flake .#<host> --sudo   # or boot, see above
jj bookmark set master -r <change> && jj git push
```
