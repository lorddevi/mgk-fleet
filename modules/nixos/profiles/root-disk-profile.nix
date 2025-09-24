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
    };

    reservedSpace = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "The amount of space to reserve to prevent ZFS performance degradation (e.g., \"20G\"). If null, no reservation is made.";
    };
  };

  config = lib.mkIf config.mgk.disks.layout.enable {

    # Configure ZFS auto-scrubbing, explicitly setting all parameters.
    services.zfs.autoScrub = {
      enable = true;
      interval = "weekly";
      pools = [ config.networking.hostName ];
    };


    # Assert that the correct number of devices is provided for the chosen layout.
    assertions = [
      {
        assertion = (
          (config.mgk.disks.layout.type == "single" && (lib.length config.mgk.disks.layout.devices) == 1) ||
          (config.mgk.disks.layout.type == "mirror" && (lib.length config.mgk.disks.layout.devices) == 2)
        );
        message = "mgk.disks.layout: You must provide 1 device for type 'single' or 2 devices for type 'mirror'.";
      }
    ];

    # Create a single, unified disko.devices configuration by merging all parts.
    disko.devices = (lib.mkMerge [

      # Part 1: The ZFS Pool definition (common to all layouts)
      {
        zpool."${config.networking.hostName}" = {
          type = "zpool";
          mode = lib.mkIf (config.mgk.disks.layout.type != "single") config.mgk.disks.layout.type;

          options = {
            ashift = "12";
            autotrim = "on";
          };

          rootFsOptions = {
            mountpoint = "none";
            acltype = "posix";
            compression = "zstd";
            dnodesize = "auto";
            normalization = "formD";
            relatime = "on";
            xattr = "sa";
            "com.sun:auto-snapshot" = "false";
          };

          # STAGE 1: New dataset layout inspired by grahamc.com
          datasets = {
            # Parent datasets
            "local"  = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe"   = { type = "zfs_fs"; options.mountpoint = "none"; };
            "system" = { type = "zfs_fs"; options.mountpoint = "none"; };

            # Non-persistent OS data
            "local/nix" = { type = "zfs_fs"; mountpoint = "/nix"; };

            # Persistent data (user and system)
            "safe/persist"      = {
              type = "zfs_fs";
              mountpoint = "/persist";
            };
            "safe/user"         = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/user/home"    = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/user/home/ld" = { type = "zfs_fs"; mountpoint = "/home/ld"; };
            "safe/user/root"    = { type = "zfs_fs"; mountpoint = "/root"; }; # Corrected path

            # Persistent data - dedicated dataset for NetworkManager
            "safe/etc"                                 = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/etc/NetworkManager"                  = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/etc/NetworkManager/system-connections" = { type = "zfs_fs"; mountpoint = "/etc/NetworkManager/system-connections"; };

            "safe/var"          = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/var/log"      = { type = "zfs_fs"; mountpoint = "/var/log"; };
            "safe/var/lib"      = { type = "zfs_fs"; mountpoint = "/var/lib"; };
            "safe/var/db"       = { type = "zfs_fs"; mountpoint = "/var/db"; };

            # Ephemeral root datasets
            "system/blank" = { type = "zfs_fs"; options.mountpoint = "none"; };
            "system/root"  = { type = "zfs_fs"; mountpoint = "/"; }; # Kept at / for Stage 1 testing

            # Reservation dataset
            "reserved" = lib.mkIf (config.mgk.disks.layout.reservedSpace != null) {
              type = "zfs_fs";
              options = {
                mountpoint = "none";
                refreservation = config.mgk.disks.layout.reservedSpace;
              };
            };
          };
        };
      }

      # Part 2: The physical disk layouts (conditional)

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
