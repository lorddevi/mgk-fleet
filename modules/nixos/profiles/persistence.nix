# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem.
# This module automatically creates secondary bind mounts under /persist
# for any declared ZFS datasets that live under the 'safe' parent.

{ config, lib, pkgs, ... }:

let
  # 1. Get all defined datasets for the root pool.
  allRootDatasets = config.disko.devices.zpool."${config.networking.hostName}".datasets;

  # 2. Filter for the datasets we want to auto-bind to a view under /persist.
  datasetsToBind = lib.filterAttrs (
    # The name of the dataset (e.g., "safe/etc/...") and its value (e.g., { mountpoint = "/etc/..."; })
    (name: value:
      # Condition 1: It must have a real mountpoint.
      value.mountpoint != null &&
      # Condition 2: The mountpoint must not be /persist itself.
      value.mountpoint != "/persist" &&
      # Condition 3: It must be a "safe" dataset, but not a user home directory.
      lib.hasPrefix "safe/" name &&
      !lib.hasPrefix "safe/user" name
    )
  ) allRootDatasets;

  # 3. Generate a fileSystems entry for each dataset to be bound.
  #    The result is an attribute set, e.g.:
  #    { "/persist/etc/NetworkManager/system-connections" = { device = "/etc/NetworkManager/system-connections"; ... }; }
  bindMounts = lib.mapAttrs' (
    (name: value: {
      # The name of the new attribute is the destination of the bind mount.
      name = "/persist${value.mountpoint}";
      # The value is the fileSystems configuration block.
      value = {
        device = value.mountpoint; # The source of the bind is the original mountpoint.
        fsType = "none";
        options = [ "bind" ];
      };
    })
  ) datasetsToBind;

  # 4. Generate tmpfiles.d rules to create the destination directories under /persist.
  tmpfilesRules = lib.mapAttrsToList (
    (name: value:
      # `name` here is the destination path, e.g., "/persist/etc/NetworkManager/system-connections"
      # We create the directory with default permissions.
      "d ${name} 0755 root root -"
    )
  ) bindMounts;

in
{
  config = {
    # 1. Persist SSH host keys (this uses the /persist junk drawer).
    services.openssh.hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      { path = "/persist/etc/ssh/ssh_host_rsa_key"; type = "rsa"; bits = 4096; }
    ];

    # 2. Generate a deterministic, persistent machine-id for each host.
    environment.etc."machine-id".text =
      lib.substring 0 32 (builtins.hashString "sha256" config.networking.hostName);

    # 3. Ensure directories exist and create the auto-generated bind mounts.
    systemd.tmpfiles.rules = [
      # Rule for the SSH junk drawer item.
      "d /persist/etc/ssh 0755 root root -"
    ] ++ tmpfilesRules; # Add our generated rules for the bind mount destinations.

    fileSystems = bindMounts; # Use our generated bind mounts.
  };
}