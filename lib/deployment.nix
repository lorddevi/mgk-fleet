# /lib/deployment.nix
#
# This file contains a function that programmatically generates the
# `nodes` attribute set for deploy-rs by reading the hosts directory.

{ inputs, deploy-rs, nixpkgs, system }:

let
  # Read all entries in the ./hosts directory.
  hostFiles = builtins.readDir (inputs.self + "/hosts");

  # Filter for directories and exclude "common".
  hostNames = builtins.filter (name: hostFiles.${name} == "directory" && name != "common") (builtins.attrNames hostFiles);

  # Function to generate a node configuration for a given host.
  mkNode = hostName:
    let
      # Get the NixOS configuration for the host from the flake's outputs.
      hostConfig = inputs.self.nixosConfigurations.${hostName}.config;
    in
    {
      # Look up the IP address from the host's own configuration.
      hostname = hostConfig.mgk.networking.ipAddress;

      # Look up the SSH port from the host's configuration.
      sshOpts = [ "-p" (toString (builtins.head hostConfig.services.openssh.ports)) ];

      # Define the deployment profiles for this node.
      profiles.system = {
        user = "root"; # The SSH user for deployment
        path = deploy-rs.lib.${nixpkgs.system}.activate.nixos inputs.self.nixosConfigurations.${hostName};
      };
    };

in
# Generate the `nodes` attribute set programmatically.
builtins.listToAttrs (map (name: { inherit name; value = mkNode name; }) hostNames)
