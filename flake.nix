# /flake.nix
#
# This is the main entry point for the entire mgk-fleet project.
# It defines all hosts and the development environment.
{
  description = "MGK Fleet - Declarative NixOS Systems";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, sops-nix, ... }@inputs:
  let
    # Import the function that generates our NixOS systems
    mkNixosSystems = import ./lib/hosts.nix;
  in
  {
    # == NixOS Systems ==
    nixosConfigurations = mkNixosSystems { inherit nixpkgs inputs; };

    # == devShell for the control node ==
    devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = with nixpkgs.legacyPackages.x86_64-linux; [
        inputs.nixos-anywhere.packages.x86_64-linux.default
        attic-client
        sops
        age
        jq
        git
        openssl
        fd
        ripgrep
        alejandra
        deadnix
        statix
        python3
        python3Packages.mypy
        python3Packages.pytest
        python3Packages.setuptools
        python3Packages.wheel
        python3Packages.pip
        python3Packages.click
        python3Packages.pyyaml
        # Direnv for automatic environment management
        direnv
      ];
    };
  };
}
