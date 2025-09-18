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
        datasets = 
          (import ../../modules/nixos/profiles/zfs-layout-system.nix) //
          (import ../../modules/nixos/profiles/zfs-layout-persist.nix);
      };
    };
  };
}