{
  config, ...
}:
{
  # Enable the standard root pool and set the mode to mirror.
  mgk.zfs.rootPool = {
    enable = true;
    mode = "mirror";
  };

  # Define the physical disks for the pool.
  disko.devices.disk = {
    nvme0 = {
      type = "disk";
      device = "/dev/nvme0n1";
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
}