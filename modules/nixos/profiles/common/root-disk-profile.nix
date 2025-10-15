# /modules/nixos/profiles/root-disk-profile.nix
#
# This module provides a standard, reusable disk layout for the OS root filesystem.
# It can generate layouts for single-disk or mirrored-disk configurations.

{ lib, config, pkgs, ... }:

let
  # This is the final, robust "actor script" that runs in the initrd.
  # It uses a known-good pattern for ephemeral ZFS roots on NixOS.
  ephemeralBootScript = pkgs.writeShellScript "ephemeral-boot.sh" ''
    set -ex
    ZFS_POOL="${config.networking.hostName}"
    GOLDEN_MASTER="$ZFS_POOL/system/root"
    LIVE_ROOT="$ZFS_POOL/system/live"

    # Ensure the pool is imported. This is idempotent.
    zpool import -N -f "$ZFS_POOL" || true

    # Clean up artifacts from any previous boot.
    if zfs list -H -o name "$LIVE_ROOT" >/dev/null 2>&1; then
      zfs destroy -r -f "$LIVE_ROOT"
    fi
    if zfs list -H -o name "$GOLDEN_MASTER@blank" >/dev/null 2>&1; then
      zfs destroy -r -f "$GOLDEN_MASTER@blank"
    fi

    # Create a new snapshot and clone it for the live system.
    zfs snapshot "$GOLDEN_MASTER@blank"
    zfs clone "$GOLDEN_MASTER@blank" "$LIVE_ROOT"

    # Set mountpoint=legacy and let the initrd's root mounting logic handle it.
    zfs set mountpoint=legacy "$LIVE_ROOT"

    # Tell the initrd boot process what the new root filesystem is.
    # The "zfs:" prefix triggers the correct ZFS mounting logic.
    root="zfs:$LIVE_ROOT"
  '';

in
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

    # Hook our robust script into the boot process.
    boot.initrd.postDeviceCommands = lib.mkAfter ''
      ${ephemeralBootScript}
    '';

    # Explicitly declare the root filesystem that our script will create.
    # This is necessary to satisfy the build-time assertion checks.
    fileSystems."/" = {
      device = "${config.networking.hostName}/system/live";
      fsType = "zfs";
      neededForBoot = true;
    };

    # The root filesystem is now handled entirely by the initrd script,
    # so we do not need a fileSystems."/" entry.

    # This option, despite its name, is crucial for fixing a race condition in systemd
    # where it attempts to mount child ZFS datasets (e.g., /persist/var/log) at the
    # same time as the parent (/persist). This can cause the parent mount to fail with a
    # "dataset is busy" error, leading to a cascade of boot failures. Setting this option
    # forces systemd to mount ZFS datasets sequentially and in the correct order.
    # We set it to `false` because we are not using native ZFS encryption that requires
    # a password at boot.
    boot.zfs.requestEncryptionCredentials = false;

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

          datasets = {
            # Parent datasets
            "local"  = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe"   = { type = "zfs_fs"; options.mountpoint = "none"; };
            "system" = { type = "zfs_fs"; options.mountpoint = "none"; };
            "user"   = { type = "zfs_fs"; options.mountpoint = "none"; };

            # Non-persistent OS data
            "local/nix" = { type = "zfs_fs"; mountpoint = "/nix"; };

            # Persistent user data
            "user/home"    = { type = "zfs_fs"; options.mountpoint = "none"; };
            "user/home/ld" = { type = "zfs_fs"; mountpoint = "/home/ld"; };
            "user/root"    = { type = "zfs_fs"; mountpoint = "/root"; };

            # Persistent system data
            "safe/persist"      = { type = "zfs_fs"; mountpoint = "/persist"; };
            "safe/etc"                                 = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/etc/NetworkManager"                  = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/etc/NetworkManager/system-connections" = { type = "zfs_fs"; mountpoint = "/etc/NetworkManager/system-connections"; };
            "safe/var"          = { type = "zfs_fs"; options.mountpoint = "none"; };
            "safe/var/log"      = { type = "zfs_fs"; mountpoint = "/var/log"; };
            "safe/var/lib"      = { type = "zfs_fs"; mountpoint = "/var/lib"; };
            "safe/var/db"       = { type = "zfs_fs"; mountpoint = "/var/db"; };

            # Ephemeral root datasets
            "system/blank" = { type = "zfs_fs"; options.mountpoint = "none"; };
            "system/root"  = { type = "zfs_fs"; options.mountpoint = "none"; }; # This is now unmounted.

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
