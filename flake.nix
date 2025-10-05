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
  {
    # == NixOS Systems ==
    # This is the main output that defines all the machines in the fleet.
    nixosConfigurations = {
      nixos-01 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; }; # Pass all flake inputs to modules
        modules = [
          # Import the main configuration for this host.
          ./hosts/nixos-01/default.nix

          # Import the NixOS modules for the tools we use.
          inputs.home-manager.nixosModules.default
          inputs.disko.nixosModules.default
        ];
      };

      orthanc = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; }; # Pass all flake inputs to modules
        modules = [
          # Import the main configuration for this host.
          ./hosts/orthanc/default.nix

          # Import the NixOS modules for the tools we use.
          inputs.home-manager.nixosModules.default
          inputs.disko.nixosModules.default
        ];
      };

      nix-cache = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; }; # Pass all flake inputs to modules
        modules = [
          # Import the main configuration for this host.
          ./hosts/nix-cache/default.nix

          # Import the NixOS modules for the tools we use.
          inputs.home-manager.nixosModules.default
          inputs.disko.nixosModules.default
          inputs.sops-nix.nixosModules.sops
          inputs.attic.nixosModules.atticd
        ];
      };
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
