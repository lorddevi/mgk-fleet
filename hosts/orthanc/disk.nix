{
  disko.devices = {
    disk = {
      nvme0 = {
        type = "disk";
        device = "/dev/nvme0n1";
        
        # Thoroughly wipe the disk before partitioning.
        prePartitioningCommands = ''
          sgdisk --zap-all /dev/nvme0n1
          wipefs -a /dev/nvme0n1
        '';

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
            zfs = { size = "100%"; };
          };
        };
      };
      nvme1 = {
        type = "disk";
        device = "/dev/nvme1n1";

        # Thoroughly wipe the second disk.
        prePartitioningCommands = ''
          sgdisk --zap-all /dev/nvme1n1
          wipefs -a /dev/nvme1n1
        '';

        content = {
          type = "gpt";
          partitions = {
            # A second boot partition for redundancy. The NixOS bootloader will be installed to both.
            boot = {
              size = "512M";
              type = "EF00";
            };
            zfs = { size = "100%"; };
          };
        };
      };
    };

    zpool = {
      "orthanc" = {
        type = "zpool";
        # Create a mirror of the two ZFS partitions for data redundancy.
        mode = "mirror";
        devices = [ "/dev/nvme0n1p2" "/dev/nvme1n1p2" ];

        rootFsOptions = {
          compression = "zstd";
          "com.sun:auto-snapshot" = "false";
        };

        # The dataset layout is identical to our plan.
        datasets = {
          "local"   = { type = "zfs_fs"; mountpoint = "none"; };
          "persist" = { type = "zfs_fs"; mountpoint = "none"; };
          "system"  = { type = "zfs_fs"; mountpoint = "none"; };

          "local/nix"     = { type = "zfs_fs"; mountpoint = "/nix"; };
          "local/var"     = { type = "zfs_fs"; mountpoint = "none"; };
          "local/var/log" = { type = "zfs_fs"; mountpoint = "/var/log"; };
          "local/var/lib" = { type = "zfs_fs"; mountpoint = "/var/lib"; };

          "persist/home"      = { type = "zfs_fs"; mountpoint = "none"; };
          "persist/home/root" = { type = "zfs_fs"; mountpoint = "/root"; };
          "persist/home/ld"   = { type = "zfs_fs"; mountpoint = "/home/ld"; };
          "persist/safe"      = { type = "zfs_fs"; mountpoint = "/safe"; };

          "system/blank" = { type = "zfs_fs"; mountpoint = "none"; };
          "system/root"  = { type = "zfs_fs"; mountpoint = "/"; };
        };
      };
    };
  };
}
