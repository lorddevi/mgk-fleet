# /modules/nixos/roles/base-server.nix
#
# This role defines a basic server, importing all foundational profiles.

{
  inputs,
  ...
}:
{
  imports = [
    (import ../profiles/common { inherit inputs; })
    #../profiles/features/attic-client.nix
  ];
}
