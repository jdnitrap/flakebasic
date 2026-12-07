{
  description = "NixOS for zenbook-um3406ga, ilenovo, inixos, and katana";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Fleet console (manages jdnitrap/flakebasic3, not this dendritic tree).
    nixos-manager.url = "github:TheOlympusCloud/nixos-manager";
    nixos-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Push-deploy CLI for flakebasic3 (colmenaHive); 0.6+ needed — not pkgs.colmena.
    colmena.url = "github:nix-community/colmena";
    colmena.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (import-tree ./modules);
}
