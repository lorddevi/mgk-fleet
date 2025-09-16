# /modules/nixos/profiles/network.nix
#
# Enables and configures NetworkManager with a declarative static IP profile.

{ config, lib, ... }:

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
      default = [ "1.1.1.1" ]; # Default to Cloudflare DNS as requested.
    };
  };

  # --- Configure the System ---
  # This part reads the values from the options above to build the config.
  config = {
    # Enable NetworkManager.
    networking.networkmanager.enable = true;

    # Define a declarative connection profile for the primary LAN interface.
    networking.networkmanager.ensureProfiles.profiles = {
      "LAN" = {
        connection.id = "LAN";
        connection.type = "ethernet";
        connection.interface-name = config.mgk.networking.interface;
        ipv4 = {
          method = "manual";
          addresses = "${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet}";
          gateway = config.mgk.networking.gateway;
          dns = lib.concatStringsSep ";" config.mgk.networking.dns;
        };
      };
    };

    
  };
}
