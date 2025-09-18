{
  config, ...
}:
{
  # Enable the standard root pool, using the default "stripe" mode.
  mgk.zfs.rootPool.enable = true;

  # Define the physical disk for the pool.
  disko.devices.disk = {
    main = {
      type = "disk";
      device = "/dev/sda";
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
              # The pool name is now derived automatically from the hostname
              pool = config.networking.hostName;
            };
          };
        };
      };
    };
  };
}
