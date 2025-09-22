# /modules/nixos/profiles/root-disk-profile.nix
#
# This module provides a standard, reusable disk layout for the OS root filesystem.
# It can generate layouts for single-disk or mirrored-disk configurations.

{ lib, config, ... }:

{
  options.mgk.disks.layout = {
    enable = lib.mkEnableOption "standard root disk layout";

    type = lib.mkOption {
      type = lib.types.enum [ "single" "mirror" ];
      default = "single";
      description = "The type of disk layout to use for the root filesystem.";
    };

    devices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "A list of disk devices to use for the layout (one for 'single', two for 'mirror').";
      # Add an assertion to ensure the correct number of devices is provided.
      check = x: (
        if config.mgk.disks.layout.type == "single" then (lib.length x) == 1
        else if config.mgk.disks.layout.type == "mirror" then (lib.length x) == 2
        else true
      );
      checkMsg = "Incorrect number of devices provided for the selected layout type.";
    };
  };

  config = lib.mkIf config.mgk.disks.layout.enable {

    # This section replaces the zfs-root-pool.nix module
    disko.devices.zpool."${config.networking.hostName}" = {
      type = "zpool";
      mode = lib.mkIf (config.mgk.disks.layout.type != "single") config.mgk.disks.layout.type;

      options = {
        ashift = "12";
        autotrim = "on";
      };

      rootFsOptions = {
        acltype = "posix";
        compression = "zstd";
        dnodesize = "auto";
        normalization = "formD";
        relatime = "on";
        xattr = "sa";
        "com.sun:auto-snapshot" = "false";
      };

      # This section replaces the zfs-layout-*.nix files
      datasets = {
        "local"   = { type = "zfs_fs"; mountpoint = null; };
        "persist" = { type = "zfs_fs"; mountpoint = null; };
        "system"  = { type = "zfs_fs"; mountpoint = null; };
        "local/nix"     = { type = "zfs_fs"; mountpoint = "/nix"; };
        "local/var"     = { type = "zfs_fs"; mountpoint = null; };
        "local/var/log" = { type = "zfs_fs"; mountpoint = "/var/log"; };
        "local/var/lib" = { type = "zfs_fs"; mountpoint = "/var/lib"; };
        "persist/home"      = { type = "zfs_fs"; mountpoint = null; };
        "persist/home/root" = { type = "zfs_fs"; mountpoint = "/root"; };
        "persist/home/ld"   = { type = "zfs_fs"; mountpoint = "/home/ld"; };
        "persist/safe"      = { type = "zfs_fs"; mountpoint = "/safe"; };
        "system/blank" = { type = "zfs_fs"; mountpoint = null; };
        "system/root"  = { type = "zfs_fs"; mountpoint = "/"; };
      };
    };

    # This section generates the appropriate disk layouts
    disko.devices = (lib.mkMerge [
      # Single-disk layout
      (lib.mkIf (config.mgk.disks.layout.type == "single") {
        disk.main = {
          device = builtins.elemAt config.mgk.disks.layout.devices 0;
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              boot = {
                size = "512M";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                };
              };
              zfs = {
                size = "100%";
                content = { type = "zfs"; pool = config.networking.hostName; };
              };
            };
          };
        };
      })

      # Mirrored-disk layout
      (lib.mkIf (config.mgk.disks.layout.type == "mirror") {
        disk = {
          "disk-0" = {
            device = builtins.elemAt config.mgk.disks.layout.devices 0;
            type = "disk";
            content = {
              type = "gpt";
              partitions = {
                bios = { size = "1M"; type = "EF02"; };
                esp = {
                  size = "512M";
                  type = "EF00";
                  content = { type = "mdraid"; name = "boot"; };
                };
                zfs = {
                  size = "100%";
                  content = { type = "zfs"; pool = config.networking.hostName; };
                };
              };
            };
          };
          "disk-1" = {
            device = builtins.elemAt config.mgk.disks.layout.devices 1;
            type = "disk";
            content = {
              type = "gpt";
              partitions = {
                bios = { size = "1M"; type = "EF02"; };
                esp = {
                  size = "512M";
                  type = "EF00";
                  content = { type = "mdraid"; name = "boot"; };
                };
                zfs = {
                  size = "100%";
                  content = { type = "zfs"; pool = config.networking.hostName; };
                };
              };
            };
          };
        };
        mdadm.boot = {
          type = "mdadm";
          level = 1;
          metadata = "1.0";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
      })
    ]);
  };
}
