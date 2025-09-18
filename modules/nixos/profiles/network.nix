# /modules/nixos/profiles/network.nix
#
# Enables and configures NetworkManager with a declarative static IP profile.

{ config, lib, pkgs, ... }:

{
  # --- Define Custom Options ---
  # This creates a structured, typed "interface" for our module.
  # Each host will provide values for these options in its own config file.
  options.mgk.networking = {
    interface = lib.mkOption {
      type = lib.types.str;
      description = "The name of the primary network interface.";
    };
    ipAddress = lib.mkOption {
      type = lib.types.str;
      description = "The static IPv4 address.";
    };
    subnet = lib.mkOption {
      type = lib.types.int;
      description = "The IPv4 subnet prefix length (e.g., 24).";
    };
    gateway = lib.mkOption {
      type = lib.types.str;
      description = "The IPv4 gateway address.";
    };
    dns = lib.mkOption {
      type = with lib.types; listOf str;
      description = "A list of DNS server IP addresses.";
      default = [ "1.1.1.1" "1.0.0.1" ]; # Default to Cloudflare DNS
    };
  };

  # --- Configure the System ---
  config = {
    # Use NetworkManager for all networking.
    networking.networkmanager.enable = true;

    # Disable other network management tools to ensure NetworkManager is in control.
    networking.useDHCP = lib.mkForce false;
    networking.useNetworkd = lib.mkForce false;
    systemd.network.enable = lib.mkForce false;

    # Declaratively create a connection profile by writing the keyfile directly.
    # This is the most compatible method and does not depend on specific
    # NixOS NetworkManager options, which seem to be missing or changed in your revision.
    environment.etc."NetworkManager/system-connections/LAN.nmconnection" = {
      # This ensures the file has the correct permissions (readable only by root)
      mode = "0600";
      text = ''
        [connection]
        id=LAN
        type=ethernet
        interface-name=${config.mgk.networking.interface}
        autoconnect=true

        [ipv4]
        method=manual
        address1=${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet},${config.mgk.networking.gateway}
        dns=${lib.concatStringsSep ";" config.mgk.networking.dns}

        [ipv6]
        method=disabled
      '';
    };

    # Set system-wide DNS and gateway. NetworkManager will use the profile's
    # settings, but this is good practice for consistency.
    networking.defaultGateway = config.mgk.networking.gateway;
    networking.nameservers = config.mgk.networking.dns;
  };
}