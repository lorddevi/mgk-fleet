{
  config, ...
}:
{
  # Enable the standard root pool and set the mode to mirror.
  mgk.zfs.rootPool = {
    enable = true;
    mode = "mirror";
  };

  disko.devices = {
    disk = {
      nvme0 = {
        type = "disk";
        device = "/dev/nvme0n1";
        content = {
          type = "gpt";
          partitions = {
            # BIOS boot partition for GRUB compatibility
            bios = {
              size = "1M";
              type = "EF02";
            };
            # EFI partition, component of the 'boot' mdadm array
            esp = {
              size = "512M";
              type = "EF00";
              content = {
                type = "mdraid";
                name = "boot";
              };
            };
            # ZFS partition for the root pool
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = config.networking.hostName;
              };
            };
          };
        };
      };
      nvme1 = {
        type = "disk";
        device = "/dev/nvme1n1";
        content = {
          type = "gpt";
          partitions = {
            # BIOS boot partition for GRUB compatibility
            bios = {
              size = "1M";
              type = "EF02";
            };
            # EFI partition, component of the 'boot' mdadm array
            esp = {
              size = "512M";
              type = "EF00";
              content = {
                type = "mdraid";
                name = "boot";
              };
            };
            # ZFS partition for the root pool
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = config.networking.hostName;
              };
            };
          };
        };
      };
    };

    # Define the 'boot' mdadm array itself
    mdadm = {
      boot = {
        type = "mdadm";
        level = 1;
        metadata = "1.0"; # Critical for UEFI compatibility
        # Devices are implicitly found by the 'name' property in the partitions above
        content = {
          type = "filesystem";
          format = "vfat";
          mountpoint = "/boot";
          mountOptions = [ "umask=0077" ];
        };
      };
    };

    # The zpool is automatically created by the zfs-root-pool.nix module
  };
}
