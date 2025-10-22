# /modules/nixos/profiles/features/virtualbox-guest.nix
#
# This feature enables the VirtualBox Guest Additions, which are essential
# for performance and integration in a VirtualBox environment.

{
  virtualisation.virtualbox.guest.enable = true;
  virtualisation.virtualbox.guest.dragAndDrop = true;
}
