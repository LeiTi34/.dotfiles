{ ... }:
{
  configurations.nixos.TR.module = {
    networking.hostName = "TR";

    boot = {
      loader.efi.canTouchEfiVariables = true;
      # Secure Boot via lanzaboote (feature secure-boot) replaces systemd-boot.
      # The 1 GiB ESP also holds the EAC boot path (feature eac).
      lanzaboote.configurationLimit = 6;
    };

    # The TPM is a discrete module; the BIOS must select it (docs/eac.md), not
    # the fTPM: with BIOS A.89 tpm_crb can't claim that one ("ACPI region does
    # not cover the entire command/response buffer", -EBUSY), and systemd then
    # waits 90 s for /dev/tpmrm0 on every boot.

    # AX210 Wi-Fi/Bluetooth firmware
    hardware.enableRedistributableFirmware = true;
    zramSwap.enable = true;

    system.stateVersion = "26.05";
  };
}
