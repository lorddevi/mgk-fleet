# /modules/nixos/profiles/base/base.nix
#
# This is a meta-profile that imports all foundational profiles required by every machine.

{ inputs, ... }:

let
  # Import the .sops.yaml file into the Nix store
  sops-yaml = inputs.self + "/.sops.yaml";
in
{
  imports = [
    ./network.nix
    ./persistence.nix
    ./root-disk-profile.nix
    ./ssh.nix

    # Core NixOS modules that every system needs.
    inputs.home-manager.nixosModules.default
    inputs.disko.nixosModules.default
    inputs.sops-nix.nixosModules.sops
  ];

  # Configure sops-nix
  sops.defaultSopsFile = sops-yaml;
  # Disable validation of sops files at build time since they're encrypted
  sops.validateSopsFiles = false;
}
