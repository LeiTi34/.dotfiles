# Todo

Open tasks.

## configs/ migration

Move every machine to the `configs/<app>/` layout with
[configs-migration.md](configs-migration.md):

- [x] LTNX-LeiAle1 (NixOS)
- [ ] PCNX-LeiAle1 (NixOS); before the rebuild also check that `id -u alex`
  is 1000 and `getent group 1000` is empty or `alex` (the account gets
  uid/gid 1000 and the primary group `alex`)
- [x] TR (NixOS)
- [ ] X1C6 (Arch)

Once all four are done, delete `docs/configs-migration.md`, its links in
README.md and AGENTS.md, and this section.

## NetBird client on the hosts

The `netbird` feature and OpenCode's `9router` provider are in place
([netbird.md](netbird.md)); per host, after the rebuild:

- [ ] `netbird up` (browser login); `netbird status -d` shows the
  peers, the route `192.168.0.0/24` and the nameserver group;
  `dig +short vault.leidwein.com` gives the LAN address, also away from home.
  Hosts that already ran the `home` client: remove it as in
  [netbird.md](netbird.md#login).
- [ ] `curl -s -o /dev/null -w '%{http_code}\n' https://ai.leidwein.com/v1/models`
  gives 200 with NetBird connected.
- [ ] Delete the old Pangolin login `~/.config/pangolin`.
- [ ] Work network (LTNX-LeiAle1 docked, PCNX-LeiAle1): on the work cable
  `netbird status -d` stays connected (relay or P2P) and the LAN is
  reachable. The cable firewall drops UDP flows that start with a WireGuard
  handshake; NetBird's start with ICE/STUN, and its relay runs on 443.
- Hosts: [ ] LTNX-LeiAle1, [ ] PCNX-LeiAle1, [ ] TR, [ ] X1C6 (Arch)

## Hosts as binary caches

Each host is used by the others once its public key is in the config
([nix-cache.md](nix-cache.md#add-a-host)):

- Hosts: [ ] LTNX-LeiAle1, [ ] PCNX-LeiAle1, [x] TR

## Fortinet VPN as a private connection

NetworkManager-openconnect (1.2.10) doesn't declare
`supports-safe-private-file-access`, so the Fortinet connection has to be
system-wide with agent-owned secrets ([vpn.md](vpn.md#fortinet-ssl-vpn-forticlient)).
Once a release in nixpkgs declares it, switch the connection to
`connection.permissions user:alex` without the `*-flags=1` and update
[vpn.md](vpn.md).

## TR first-boot checks

TR was reinstalled from Arch as NixOS with `/home` kept. Still to check at
the machine:

- [ ] rbw: both profiles (`rbw config set pinentry rbw-pinentry-keyring`),
  then `ssh-add -l`
- [ ] Steam games start (missing Proton-GE versions: protonup-qt)
- [ ] Hyprland session via GDM with both monitors:
  `modules/hosts/TR/monitors.lua` matches `hyprctl monitors`
- [ ] Xbox controller pairs (xpadneo)
- [ ] Sunshine: `output_name = 1` in `~/.config/sunshine/sunshine.conf` is
  the second monitor; adjust it for one monitor
- [ ] Zen: delete the empty profile `default` in `about:profiles`
- [ ] Port what's worth keeping from the commit "wip(TR): uncommitted
  changes from TR" (nvim treesitter rewrite, DMS settings, opencode) into
  `configs/`, then abandon it

## Hibernate mode (LTNX-LeiAle1)

With BIOS 01.06.02, a resume from hibernate can leave the ACPI tables
unusable. Linux executes the firmware's tables in place, in ACPI reclaim
memory that isn't part of the hibernation image. The resume is a cold boot,
and the firmware doesn't always lay the tables out the same way: seen once,
every table from `HP_XHC_P` (0x69F95000 at boot) downwards had moved down
by one page, with a `BERT` (boot error record) present that the original
boot didn't have. The kernel then runs garbage for those tables:

- `\_WAK` aborts (`Could not resolve symbol [\_SB.ED21.QE]`); the embedded
  controller's helpers call `\_SB.ED21`, so battery (`BAT0._STA`), AC
  (`AC._PSR`) and lid/dock state are unreadable and ACPI errors repeat
  every few seconds;
- `DptfTabl`: the thermal zones TCPU, SEN1, SEN2 and SEN6 are disabled
  ("Unable to get temperature, disabling!");
- `NHLT`: the SOF audio driver oopses in `intel_nhlt_get_endpoint_blob` the
  first time PipeWire opens the internal card. The pipewire process is left
  a zombie and audio dies again whenever the internal speakers or mic are
  used.

Nothing recovers this at runtime; only a reboot does. `acpi=copy_dsdt`
covers the DSDT alone (the kernel can copy no other table), which is why
the DSDT-only failures ("The DSDT has been corrupted or replaced") are gone
and these remain. Compare the table headers with the boot log to confirm:
`journalctl -k -b -g 'ACPI: (SSDT|NHLT) 0x'` against
`sudo head -c 4 /sys/firmware/acpi/tables/SSDT<n>` (should be `SSDT`).

Suspend-then-hibernate also hung entering S4 after the timer wake once
(screen off, keyboard backlight on, power button unresponsive), in the
`platform` mode. `HibernateMode = "shutdown"` is on trial: after a few
hibernations, check each resume with `journalctl -k -b -p 3 -g ACPI` and
`upower -d`. The firmware rebuilds the tables in both modes, so if the
breakage recurs, the options are `hibernation = false` until a BIOS update,
or `acpi_sleep=s4_hwsig` (a fresh boot instead of the resume when the
firmware reports a changed FACS hardware signature, if HP changes it).

Lid wake from hibernate doesn't work in either mode: there is no ACPI wake
device for the lid, so only the BIOS option "Power On When Lid is Opened"
(if available) can do it.

`acpi=copy_dsdt` and `HibernateMode` are in
`modules/hosts/LTNX-LeiAle1/configuration.nix`. After the next BIOS update,
drop both and retest (`HibernateDelaySec=2min` in a temporary
`/etc/systemd/sleep.conf.d/test.conf`; check `journalctl -k -b | grep DSDT`).

## Plaintext secrets

Plaintext copies of an `OPENROUTER_API_KEY` (`/etc/environment`) and the
work CIFS password (an autofs map, a commented `/etc/fstab` line,
`/etc/samba/credentials/share`) are in `~/arch-migration/etc` and on both
backup disks (see below). Rotate both; if the OpenRouter key is still needed,
keep it in rbw.

## Migration leftovers

- `~/arch-migration`: database dumps, copies of `/etc` and the ESP, and the
  `nixos-system` link, a GC root that keeps the first NixOS system in the
  store. Delete once nothing in it is needed.
- Backups of replaced files: `*.pre-hm` from Home Manager
  (`find ~ -maxdepth 4 -name '*.pre-hm'`) and `*.pre-nixos`.
- Files in `/home` that only work on Arch: `~/.scripts` (5 of 7 use
  `#!/bin/bash`), pip `--user` tools in `~/.local/bin` (shebangs point at
  Arch's Python), desktop files in `~/.local/share/applications` pointing at
  `/opt` or `/usr/bin`.

## Backup disks

The archive NVMe (`archive-840G6`: Arch root and the `home-pre-nixos*`
snapshots) and the My Passport (`backup-840G6`: pre-migration backup) can be
wiped once nothing more is needed from Arch. They also hold the sbctl key
backups listed in [secure-boot.md](secure-boot.md) and the plaintext secrets
above; keep a key copy elsewhere first.

## Repo cleanup

The stow setup (`arch`, `install`, the stow-only package folders) stays while
two other machines still run Arch. Remove it once they are migrated.

## TLP vs power-profiles-daemon (LTNX-LeiAle1)

LTNX-LeiAle1 uses power-profiles-daemon, which DMS needs for its power profile
switcher. Decide between

- power-profiles-daemon only (DMS integration, less tuning), or
- TLP with [`attic/tlp/01-elitebook.conf`](attic/tlp/01-elitebook.conf)
  (`services.tlp.settings`; DMS power switcher won't work, unless TLP's
  power-profiles compatible daemon `tlp-pd` is used)

## Battery runtime (LTNX-LeiAle1)

Check a full day on battery with power-profiles-daemon; ties in with the TLP
decision above.

## sleep-on-unplug (LTNX-LeiAle1)

Undocking with the lid closed should suspend through logind's lid recheck
([power.md](power.md)). Test: dock, close the lid, unplug the dock;
`journalctl -u systemd-logind -b` shows "Suspending, then hibernating..."
within ~30 s. If it does, delete
[`attic/sleep-on-unplug/`](attic/sleep-on-unplug/) and this section; if
not, port it (`systemd.services` unit plus `services.udev.extraRules`).

## Speakers (LTNX-LeiAle1)

Both Cirrus CS35L54 amps bind, load their firmware and apply calibration
(kernel 6.18). Check whether the internal speakers actually play.

## Sensor hub (LTNX-LeiAle1)

The ISH firmware doesn't load (`intel_ish_ipc: ISH loader: load firmware:
intel/ish/ish_lnlm.bin`, then `cmd 2 failed 10`), so the hub's sensors
(ambient light, accelerometer, ...) are unavailable. Check whether anything
needs them.

## TPM enrollment docs

`modules/features/measured-boot.nix` points to [secure-boot.md](secure-boot.md)
for the manual LUKS enrollment (TPM2 + PIN), but that step isn't documented
there yet.

## Easy Anti-Cheat on TR

- [ ] Do the setup in [eac.md](eac.md#setup-tr-msi-x399-sli-plus) at the
  machine, then check that Fortnite gets into a match.
- [ ] eacnix is a small community fork (the original is archived). If it
  stops following Fedora's kernels, switch to another fork or project; if
  NixOS gets a signed kernel that Epic trusts
  ([nixpkgs#549372](https://github.com/NixOS/nixpkgs/issues/549372)), drop
  the `eac` feature.

## Mesa 26.2 pin on TR

Mesa 26.3.1's ACO (the RADV shader compiler) miscompiles a game's compute
shaders: valid SPIR-V in, a native segfault out, crashing with `0xc0000005`
in `vkCreateComputePipelines` (exit code 3) after 1–2.5 minutes. Mesa's
validator prints hundreds of `ACO ERROR`s (register-class and SSA-dominance
violations on `buffer_atomic_add`). `modules/hosts/TR/mesa.nix` keeps TR's
driver set (`hardware.graphics.package`, `package32`) on mesa 26.2.6 from
the `nixpkgs-mesa` input. Once nixos-26.11 has a mesa with the fix, test
the game with it, then delete the file and the input (`nix run
'.#write-flake'`, `nix flake lock`).

## devenv from the stable nixpkgs

devenv bundles Nix 2.35, which doesn't compile against libgit2 2.0, and
nixpkgs-unstable builds it with that (`git_status_list` was not declared, in
`nix-fetchers`). `modules/features/dev-toolchains.nix` takes devenv from the
system's nixpkgs instead. Once devenv builds in nixpkgs-unstable again, go
back to `pkgs.devenv`.

## VA-API video encoding in Helium (LTNX-LeiAle1)

With `AcceleratedVideoEncoder`, the camera stream Helium sends in Teams
calls shows a green bar at the bottom for the other participants (the
local preview is fine): the hardware encoder pads the frame to 16-pixel
blocks and the receivers show the padding. `modules/features/helium-browser.nix`
leaves the feature out. After Mesa or Helium updates, re-add it, check
`encoderImplementation` in `chrome://webrtc-internals` and have someone in a
call look at the picture.

## lanzaboote fwupd integration

lanzaboote's `fwupd-efi` unit sets `FWUPD_EFIAPPDIR`, which fwupd 2.x
ignores; the `secure-boot` feature works around it with a bind mount (see
[secure-boot.md](secure-boot.md)). Report upstream and drop the workaround
once lanzaboote handles it.
