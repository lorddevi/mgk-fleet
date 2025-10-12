# /modules/nixos/roles/base-server.nix
#
# This role defines a basic server, importing all foundational profiles.

{
  inputs,
  ...
}:
{
  imports = [
    (import ../../nixos/profiles/base/base.nix { inherit inputs; })
  ];
}
