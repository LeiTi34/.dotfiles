{ inputs, ... }:
{
  # nixos-26.11 right before mesa 26.3.0: mesa 26.2.6.
  flake-file.inputs.nixpkgs-mesa.url = "github:NixOS/nixpkgs/275fb5a7b1901b729b313b41a619eb39d821ee38";

  # Mesa 26.3's ACO miscompiles some games' compute shaders (segfault in
  # vkCreateComputePipelines), so TR's driver set stays on 26.2 until a fixed
  # release: docs/todo.md (Mesa 26.2 pin on TR).
  configurations.nixos.TR.module =
    { pkgs, ... }:
    let
      mesaPkgs = inputs.nixpkgs-mesa.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      hardware.graphics = {
        package = mesaPkgs.mesa;
        package32 = mesaPkgs.pkgsi686Linux.mesa;
      };
    };
}
