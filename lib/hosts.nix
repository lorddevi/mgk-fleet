# /lib/hosts.nix
#
# This file contains a function that programmatically generates the
# nixosConfigurations for all hosts defined in the ./hosts directory.

{ nixpkgs, inputs }:

let
  # Function to generate a NixOS system configuration for a given host.
  mkSystem = hostName: nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs hostName; };
    modules = [
      # Pass flake inputs to home-manager modules
      {
        home-manager.extraSpecialArgs = { inherit inputs; };
      }

      # Import the main configuration for the host.
      ../hosts/${hostName}/default.nix
    ];
  };

  # Read all entries in the ./hosts directory.
  hostFiles = builtins.readDir ../hosts;

  # Filter for directories and exclude "common".
  hostNames = builtins.filter (name: hostFiles.${name} == "directory" && name != "common") (builtins.attrNames hostFiles);

in
# Generate the nixosConfigurations attribute set programmatically.
builtins.listToAttrs (map (name: { inherit name; value = mkSystem name; }) hostNames)
