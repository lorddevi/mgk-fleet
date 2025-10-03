# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem.

{ config, lib, pkgs, ... }:

let
  # 1. Get all defined datasets for the root pool.
  allRootDatasets = config.disko.devices.zpool."${config.networking.hostName}".datasets;

  # 2. Filter for the datasets we want to auto-bind to a view under /persist.
  datasetsToBind = lib.filterAttrs (
    (name: value:
      # This logic finds all datasets under `safe` that have a real mountpoint,
      # excluding the /persist junk drawer itself and user home directories.
      value.mountpoint != null &&
      value.mountpoint != "/persist" &&
      lib.hasPrefix "safe/" name
    )
  ) allRootDatasets;

  # 3. Generate a fileSystems entry for each dataset to be bound.
  bindMounts = lib.mapAttrs' (
    (name: value: {
      name = "/persist${value.mountpoint}";
      value = {
        device = value.mountpoint;
        fsType = "none";
        options = [ "bind" ];
      };
    })
  ) datasetsToBind;

  # 4. Generate tmpfiles.d rules to create the destination directories under /persist.
  tmpfilesRules = lib.mapAttrsToList (
    (name: value:
      "d ${name} 0755 root root -"
    )
  ) bindMounts;

in
{
  config = {
    # 2. Ensure directories exist and create the auto-generated bind mounts.
    systemd.tmpfiles.rules = tmpfilesRules; # Add our generated rules for the bind mount destinations.

    fileSystems = bindMounts; # Use our generated bind mounts.
  };
}