# /modules/nixos/profiles/base/base.nix
#
# This is a meta-profile that imports all foundational profiles required by every machine.

{ inputs, ... }:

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
}
