{
  disko.devices = {
    disk = {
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
                pool = "orthanc";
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
                pool = "orthanc";
              };
            };
          };
        };
      };
    };

    zpool = {
      "orthanc" = {
        type = "zpool";
        mode = "mirror";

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
