# /modules/nixos/profiles/base/base.nix
#
# This is a meta-profile that imports all foundational profiles required by every machine.

{ inputs, ... }:

let
  lib = inputs.nixpkgs.lib;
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

  # Define a custom option for the secrets directory
  # Hosts can optionally override this if they use a custom secrets directory structure
  options.mgk.secretsDir = lib.mkOption {
    type = lib.types.path;
    default = ../../secrets;
    description = "Base directory for host-specific encrypted secrets";
  };

  # Configure sops-nix
  #config.sops = {
  #  #defaultSopsFile = inputs.self + "/.sops.yaml";
  #  # Disable validation of sops files at build time since they're encrypted
  #  validateSopsFiles = false;
  #  age.keyFile = "/home/ld/.local/secrets/sops/arda/age.key";
  #};
  #config.sops.age.keyFile = "/home/ld/.local/secrets/sops/arda/age.key";
}
