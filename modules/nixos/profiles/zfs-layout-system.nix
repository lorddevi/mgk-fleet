# /modules/nixos/profiles/zfs-layout-system.nix
#
# Defines the standard ZFS dataset layout for the core NixOS system
# and other non-persistent data.

{
  "local"   = { type = "zfs_fs"; mountpoint = null; };
  "persist" = { type = "zfs_fs"; mountpoint = null; };
  "system"  = { type = "zfs_fs"; mountpoint = null; };

  "local/nix"     = { type = "zfs_fs"; mountpoint = "/nix"; };
  "local/var"     = { type = "zfs_fs"; mountpoint = null; };
  "local/var/log" = { type = "zfs_fs"; mountpoint = "/var/log"; };
  "local/var/lib" = { type = "zfs_fs"; mountpoint = "/var/lib"; };

  "system/blank" = { type = "zfs_fs"; mountpoint = null; };
  "system/root"  = { type = "zfs_fs"; mountpoint = "/"; };
}
