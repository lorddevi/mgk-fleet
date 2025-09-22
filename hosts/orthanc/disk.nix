{
  # This file now only needs to declare which disks to use and which layout type to apply.
  # The new root-disk-profile.nix module handles all the complex configuration.

  mgk.disks.layout = {
    enable = true;
    type = "mirror";
    devices = [ "/dev/nvme0n1" "/dev/nvme1n1" ];
    reservedSpace = "400G";
  };
}