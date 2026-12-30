# Easy Anti-Cheat (Fortnite)

Easy Anti-Cheat (EAC) Linux v2 only lets a game start on a kernel signed by a
distribution Epic trusts, and NixOS isn't one of them
([nixpkgs#549372](https://github.com/NixOS/nixpkgs/issues/549372)). The `eac`
feature (`modules/features/eac.nix`, used by TR) adds a second boot entry,
"NixOS EAC", with [eacnix](https://github.com/rehmano/eacnix): the same NixOS
system on Fedora's signed kernel, started through Fedora's Microsoft-signed
shim and Fedora's GRUB.

| Boot | Chain | Use |
|---|---|---|
| normal (default) | lanzaboote, own keys ([secure-boot.md](secure-boot.md)) | everything else |
| NixOS EAC | shim → GRUB → Fedora kernel, `specialisation.eac` | games with EAC |

EAC requires Secure Boot, a TPM 2.0 with measured boot, the IOMMU without
passthrough, `lockdown=integrity`, kexec disabled on the kernel command line,
the BPF LSM and only signed kernel modules. eacnix sets the kernel side; the
rest is firmware setup.

## Playing

```sh
sudo eac-reboot     # boots "NixOS EAC" once; the next reboot is normal again
sudo eacnix-check   # in the EAC boot: checks every requirement
```

Then start Fortnite from the Epic Games Launcher (feature
`epic-games-launcher`), which downloads GE-Proton itself. On the first start
the game asks for the password (pkexec) to install Epic's service:
`/usr/local/bin/easyanticheat_eos` and its units in
`/usr/lib/systemd/system`. It runs as root, updates itself, and is outside
Nix, so a rollback doesn't remove it:
`sudo /usr/local/bin/easyanticheat_eos uninstall standalone`. Its log is
`~/.cache/com.epicgames.easyanticheat/service.log`.

`eacnix-check` may warn that the GPU's IOMMU group is in passthrough mode;
the AMD driver does that itself, and EAC accepts it.

## Limits of the EAC boot

- No locally built kernel modules: VirtualBox and xpadneo are off.
- Xbox controllers work over Bluetooth (`hid-microsoft`, with rumble), not
  over USB: Fedora has `xpad` in `kernel-modules-extra`, which eacnix doesn't
  package.
- No hibernation (lockdown).
- Rebuild there with `nixos-rebuild boot`, not `switch`: `switch` activates
  the normal system on the Fedora kernel.
- The kernel only changes when the eacnix input is bumped (the `update`
  skill).

## Setup (TR, MSI X399 SLI PLUS)

Menu names can differ between BIOS versions.

1. The TPM header (JTPM1) is LPC, 14-1 pin: it takes MSI's MS-4136 or a
   module with the same pinout, not an SPI one. BIOS, Settings → Security →
   Trusted Computing: Security Device Support "Enable", AMD fTPM switch
   "OffBoard LPC TPM" (`modules/hosts/TR/configuration.nix` says why not the
   fTPM), Device Select "Auto". "NO Security Device Found" there means the
   board doesn't see the module. IOMMU on. Then
   `cat /sys/class/tpm/tpm0/tpm_version_major` prints `2`.
2. Create the Secure Boot keys, before the first rebuild with `secure-boot`:
   `sudo nix run nixpkgs#sbctl -- create-keys`. Back up `/var/lib/sbctl`
   (not into this repo).
3. `nixos-rebuild boot --flake .#TR --sudo`, then remove the systemd-boot
   leftovers from the ESP ([secure-boot.md](secure-boot.md#enabling), step 4),
   here also `loader/entries/nixos-*.conf`, `loader/entries/memtest86.conf`
   and `EFI/memtest86`.
4. `sudo sbctl verify`: besides `EFI/nixos/kernel-*.efi`, the files in
   `EFI/eacnix` are listed as not signed. They carry Fedora's and Microsoft's
   signatures; never sign them with sbctl.
5. Reboot; `bootctl status` shows the lanzaboote stub.
6. BIOS, Secure Boot: mode Custom, factory key provisioning off (if the BIOS
   has it, it restores the factory keys on the next boot), delete all keys.
   Boot; `sudo sbctl status` shows Setup Mode enabled. Then
   `sudo sbctl enroll-keys --microsoft`. Microsoft's certificates are needed
   for shim and the GPU's option ROM.
7. BIOS, Secure Boot: enabled, and Image Execution Policy "Deny Execute" for
   fixed and removable media. With "Always Execute" the board reports Secure
   Boot as enabled but runs unsigned files. `bootctl status` shows
   `Secure Boot: enabled (user)`.
8. `sudo eac-reboot`, then `sudo eacnix-check` without a `fail`.

If it doesn't boot: turn Secure Boot off in the BIOS. The factory keys can be
restored there too.
