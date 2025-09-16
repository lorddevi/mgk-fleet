{
  disko.devices = {
    nvme0 = {
      type = "disk";
      device = "/dev/nvme0n1";
      eraseAll = true;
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
      eraseAll = true;
      content = {
        type = "gpt";
        partitions = {
          boot = {
            size = "512M";
            type = "EF00";
          };
          zfs = { size = "100%"; };
        };
      };
    };

    zpool = {
      "orthanc" = {
        type = "zpool";
        mode = "mirror";
        devices = [ "/dev/nvme0n1p2" "/dev/nvme1n1p2" ];
        rootFsOptions = {
          compression = "zstd";
          "com.sun:auto-snapshot" = "false";
        };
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
