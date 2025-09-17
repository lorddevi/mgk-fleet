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
      default = [ "1.1.1.1" "1.0.0.1" ]; # Default to Cloudflare DNS
    };
  };

  # --- Configure the System ---
  config = {
    # Disable networkd and use NetworkManager exclusively
    networking.useNetworkd = lib.mkForce false;
    systemd.network.enable = lib.mkForce false;
    networking.useDHCP = false;
    
    # Enable NetworkManager
    networking.networkmanager = {
      enable = true;
      
      # Configure the connection using ensureProfiles
      ensureProfiles = {
        environment.etc = {
          "NetworkManager/system-connections/LAN.nmconnection" = {
            text = ''
              [connection]
              id=LAN
              type=ethernet
              interface-name=${config.mgk.networking.interface}
              uuid=${builtins.substring 0 8 (builtins.hashString "md5" "LAN-${config.mgk.networking.interface}")}
              
              [ethernet]
              
              [ipv4]
              method=manual
              address1=${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet},${config.mgk.networking.gateway}
              dns=${lib.concatStringsSep ";" config.mgk.networking.dns};
              
              [ipv6]
              method=disabled
            '';
            mode = "0600";
            user = "root";
            group = "root";
          };
        };
      };
      
      # Ensure our connection is the only one
      unmanaged = [ "interface-name:${config.mgk.networking.interface}" ];
    };
    
    # Set the default gateway and DNS
    networking.defaultGateway = config.mgk.networking.gateway;
    networking.nameservers = config.mgk.networking.dns;
  };
}
