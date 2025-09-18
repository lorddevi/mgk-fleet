# /modules/nixos/profiles/zfs-layout-persist.nix
#
# Defines the standard ZFS dataset layout for data that should
# persist across reboots in an ephemeral root setup.

{
  "persist/home"      = { type = "zfs_fs"; mountpoint = null; };
  "persist/home/root" = { type = "zfs_fs"; mountpoint = "/root"; };
  "persist/home/ld"   = { type = "zfs_fs"; mountpoint = "/home/ld"; };
  "persist/safe"      = { type = "zfs_fs"; mountpoint = "/safe"; };
}
