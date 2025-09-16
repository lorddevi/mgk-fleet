{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = "/dev/sda";
        
        # Thoroughly wipe the disk before partitioning to remove old ZFS signatures.
        prePartitioningCommands = ''
          sgdisk --zap-all /dev/sda
          wipefs -a /dev/sda
        '';

        content = {
          type = "gpt";
          partitions = {
            # EFI boot partition, required for UEFI systems.
            boot = {
              size = "512M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            # The rest of the disk is dedicated to the ZFS pool.
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "nixos-01";
              };
            };
          };
        };
      };
    };

    zpool = {
      "nixos-01" = {
        type = "zpool";
        # These options will be applied to the root dataset and inherited.
        rootFsOptions = {
          compression = "zstd";
          "com.sun:auto-snapshot" = "false"; # We will manage snapshots separately.
        };

        # Define all our datasets according to the plan.
        datasets = {
          # Non-mountable container datasets
          "local"   = { type = "zfs_fs"; mountpoint = "none"; };
          "persist" = { type = "zfs_fs"; mountpoint = "none"; };
          "system"  = { type = "zfs_fs"; mountpoint = "none"; };

          # Persistent data for the system state
          "local/nix"     = { type = "zfs_fs"; mountpoint = "/nix"; };
          "local/var"     = { type = "zfs_fs"; mountpoint = "none"; };
          "local/var/log" = { type = "zfs_fs"; mountpoint = "/var/log"; };
          "local/var/lib" = { type = "zfs_fs"; mountpoint = "/var/lib"; };

          # Persistent user data and the migration staging area
          "persist/home"      = { type = "zfs_fs"; mountpoint = "none"; };
          "persist/home/root" = { type = "zfs_fs"; mountpoint = "/root"; };
          "persist/home/ld"   = { type = "zfs_fs"; mountpoint = "/home/ld"; };
          "persist/safe"      = { type = "zfs_fs"; mountpoint = "/safe"; };

          # Ephemeral OS datasets
          "system/blank" = { type = "zfs_fs"; mountpoint = "none"; };
          "system/root"  = { type = "zfs_fs"; mountpoint = "/"; };
        };
      };
    };
  };
}
