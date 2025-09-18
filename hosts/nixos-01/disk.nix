{
  disko.devices = {
    disk = {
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
        rootFsOptions = {
          compression = "zstd";
          "com.sun:auto-snapshot" = "false";
        };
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
    };
  };
}
      "persist/home/root" = { type = "zfs_fs"; mountpoint = "/root"; };
          "persist/home/ld"   = { type = "zfs_fs"; mountpoint = "/home/ld"; };
          "persist/safe"      = { type = "zfs_fs"; mountpoint = "/safe"; };
          "system/blank" = { type = "zfs_fs"; mountpoint = null; };
          "system/root"  = { type = "zfs_fs"; mountpoint = "/"; };
        };
      };
    };
  };
}
