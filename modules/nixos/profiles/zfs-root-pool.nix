# /modules/nixos/profiles/zfs-root-pool.nix
#
# This module defines a standard, reusable ZFS root pool configuration for disko.
# It automatically names the pool based on the hostname and includes best-practice
# ZFS properties by default.

{ config, lib, ... }:

{
  # Define the custom options that hosts can use to configure their root pool.
  options.mgk.zfs.rootPool = {
    enable = lib.mkEnableOption "standard MGK root ZFS pool";

    mode = lib.mkOption {
      type = lib.types.str;
      default = "stripe"; # "stripe" is disko's term for a single-disk pool
      description = "The ZFS pool topology (e.g., stripe, mirror, raidz).";
    };
  };

  # Generate the configuration if the module is enabled.
  config = lib.mkIf config.mgk.zfs.rootPool.enable {
    disko.devices.zpool."${config.networking.hostName}" = {
      type = "zpool";

      # Set the pool topology, but only if it's not the default "stripe",
      # as disko doesn't use a mode for single-disk pools.
      mode = lib.mkIf (config.mgk.zfs.rootPool.mode != "stripe") config.mgk.zfs.rootPool.mode;

      # Pool-level properties (for zpool create)
      options = {
        ashift = "12";
        autotrim = "on";
      };

      # Inheritable dataset properties for the root dataset and its children
      rootFsOptions = {
        acltype = "posix";
        compression = "zstd";
        dnodesize = "auto";
        normalization = "formD";
        relatime = "on";
        xattr = "sa";
        "com.sun:auto-snapshot" = "false";
      };

      # Import the standardized dataset layouts
      datasets =
        (import ./zfs-layout-system.nix) //
        (import ./zfs-layout-persist.nix);
    };
  };
}
