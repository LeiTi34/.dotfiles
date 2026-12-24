# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "My System Config";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    dank-material-shell = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    darkline = {
      url = "github:anomalyco/darkline/v1.9.2";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    eacnix = {
      url = "github:rehmano/eacnix/9776346916364aa835b5d660fcaa7b13015ff438";
      inputs = {
        lanzaboote.follows = "lanzaboote";
        nixpkgs.follows = "nixpkgs";
      };
    };
    flake-file.url = "github:denful/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-unstable";
    };
    helium-browser = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    herdr = {
      url = "github:ogulcancelik/herdr";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    import-tree.url = "github:denful/import-tree";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-mesa.url = "github:NixOS/nixpkgs/275fb5a7b1901b729b313b41a619eb39d821ee38";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    opencode = {
      url = "github:anomalyco/opencode/v2.7.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    rusty-teams = {
      url = "github:danieldaeschle/rusty-teams";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    smartbulb = {
      url = "git+ssh://git@git.agrarforschung.at/andreas.mattes/smart-bulb.git";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs-unstable";
      };
    };
  };
}
