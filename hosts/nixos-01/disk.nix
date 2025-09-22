{
  # This file now only needs to declare which disks to use and which layout type to apply.
  # The new root-disk-profile.nix module handles all the complex configuration.

  mgk.disks.layout = {
    enable = true;
    type = "single";
    devices = [ "/dev/sda" ];
    reservedSpace = "6G";
  };
}