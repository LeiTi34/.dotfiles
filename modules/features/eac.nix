{ inputs, ... }:
{
  # A reviewed commit, not a branch: the input provides the kernel and boot
  # chain of the EAC boot (.opencode/skills/update/SKILL.md).
  flake-file.inputs.eacnix = {
    url = "github:rehmano/eacnix/9776346916364aa835b5d660fcaa7b13015ff438";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.lanzaboote.follows = "lanzaboote";
  };

  # Easy Anti-Cheat Linux v2 (Fortnite): a second boot entry, "NixOS EAC", that
  # runs this system on Fedora's signed kernel. Used together with the
  # secure-boot feature; see docs/eac.md.
  flake.modules.nixos.eac =
    { lib, ... }:
    {
      imports = [ inputs.eacnix.nixosModules.default ];

      eacnix = {
        enable = true;
        boot.addToBootOrder = true;
      };

      specialisation.eac.configuration = {
        # Their kernel modules are built locally, so the signed kernel refuses
        # them.
        virtualisation.virtualbox.host.enable = lib.mkForce false;
        hardware.xpadneo.enable = lib.mkForce false;

        # Epic's installer (started by the game through pkexec) puts the EAC
        # service and its units here and fails if the directories are missing.
        # The service finds its libraries through nix-ld (base feature).
        systemd.tmpfiles.rules = [
          "d /usr/local/bin 0755 root root -"
          "d /usr/lib/systemd/system 0755 root root -"
        ];
      };
    };
}
