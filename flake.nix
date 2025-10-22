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
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    attic = {
      url = "github:zhaofengli/attic";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, sops-nix, ... }@inputs:
  let
    # Import the function that generates our NixOS systems
    mkNixosSystems = import ./lib/hosts.nix;

    # Import the function that generates our deployment nodes
    mkDeployNodes = import ./lib/deployment.nix;
  in
  {
    # == NixOS Systems ==
    nixosConfigurations = mkNixosSystems { inherit nixpkgs inputs; };

    # == Deploy-RS Configuration ==
    deploy = {
      defaults = {
        sshUser = "root";
        magicRollback = true;
      };
      nodes = mkDeployNodes { inherit inputs; };
    };

    # == devShell for the control node ==
    devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = with nixpkgs.legacyPackages.x86_64-linux; [
        inputs.nixos-anywhere.packages.x86_64-linux.default
        inputs.deploy-rs.packages.x86_64-linux.default
        inputs.attic.packages.x86_64-linux.attic
        sops
        age
        jq
        git
        openssl
      ];
    };
  };
}
