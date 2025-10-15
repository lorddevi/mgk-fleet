# /modules/nixos/roles/nix-cache.nix
#
# This role defines the identity of a machine as a Nix Binary Cache server.

{
  inputs,
  ...
}:

{
  imports = [
    # Import the service profile that configures the attic daemon.
    ../profiles/services/attic-server.nix
  ];
}
