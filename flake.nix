{
  description = "NixOS for console (Flake Management appliance), zenbook-um3406ga, ilenovo, inixos, and katana";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Flake Management console (jdnitrap fork; manages flakebasic3, not this tree).
    nixos-manager.url = "github:jdnitrap/flake-management";
    nixos-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Hermes Agent (CLI); feature hermes wires it to local Ollama.
    hermes-agent.url = "github:NousResearch/hermes-agent/422ad1861856dd9b80b947fbad9f39d1580f6b41";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (import-tree ./modules);
}
