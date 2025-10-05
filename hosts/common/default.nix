# /hosts/common/default.nix
#
# Imports all common configuration modules.
{
  imports = [
    ./bootloader.nix
    ./localization.nix
    ./nix-daemon.nix
    ./pkgs-base.nix
    ./users.nix
    # ./attic-client.nix # Temporarily disabled for bootstrapping
  ];
}
