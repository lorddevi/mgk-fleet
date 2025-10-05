# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem.

{ config, lib, pkgs, ... }:

let
  # --- Auto-detection of bind mounts for ZFS datasets ---
  allRootDatasets = config.disko.devices.zpool."${config.networking.hostName}".datasets;

  datasetsToBind = lib.filterAttrs (
    (name: value:
      value.mountpoint != null &&
      value.mountpoint != "/persist" &&
      lib.hasPrefix "safe/" name
    )
  ) allRootDatasets;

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

  tmpfilesRulesForBindMounts = lib.mapAttrsToList (
    (name: value:
      "d ${name} 0755 root root -"
    )
  ) bindMounts;

  # --- Generation of rules for declarative state linking ---
  generatedLinkRules = lib.concatMap (link: [
    # Rule to create the parent directory for the destination link
    "d ${builtins.dirOf link.destination} - - - -"
    # Rule to create the symbolic link itself
    "L ${link.destination} - - - - ${link.source}"
  ]) config.mgk.persistence.links;

in
{
  # --- Option Definition ---
  options.mgk.persistence.links = lib.mkOption {
    type = lib.types.listOf (lib.types.submodule {
      options = {
        source = lib.mkOption {
          type = lib.types.str;
          description = "The source of the link (the real file under /persist).";
        };
        destination = lib.mkOption {
          type = lib.types.str;
          description = "The destination of the link (the standard path on the rootfs).";
        };
      };
    });
    default = [];
    description = "A list of files/directories to declaratively link from /persist to standard locations on the root filesystem.";
  };

  # --- Configuration ---
  config = {
    # Add all generated tmpfiles.d rules together
    systemd.tmpfiles.rules = tmpfilesRulesForBindMounts ++ generatedLinkRules;

    # Create the auto-generated bind mounts for ZFS datasets
    fileSystems = bindMounts;
  };
}