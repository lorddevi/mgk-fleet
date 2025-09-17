# /modules/nixos/profiles/network.nix
#
# Configures network interfaces using NixOS's built-in networking module.
# This provides a more reliable and maintainable network configuration.

{ config, lib, ... }:

with lib;

{
  # --- Define Custom Options ---
  options.mgk.networking = {
    interface = mkOption {
      type = types.str;
      description = "The name of the primary network interface.";
    };
    ipAddress = mkOption {
      type = types.str;
      description = "The static IPv4 address.";
    };
    subnet = mkOption {
      type = types.int;
      description = "The IPv4 subnet prefix length (e.g., 24).";
    };
    gateway = mkOption {
      type = types.str;
      description = "The IPv4 gateway address.";
    };
    dns = mkOption {
      type = with types; listOf str;
      description = "A list of DNS server IP addresses.";
      default = [ "1.1.1.1" "1.0.0.1" ]; # Default to Cloudflare DNS
    };
  };

  # --- Configure the System ---
  config = mkMerge [
    {
      # Enable NetworkManager for network management
      networking.networkmanager.enable = true;
      
      # Disable the default network configuration
      networking.useDHCP = false;
      networking.useNetworkd = false;
      
      # Configure the network interface
      networking.interfaces.${config.mgk.networking.interface} = {
        useDHCP = false;
        ipv4 = {
          addresses = [{
            address = config.mgk.networking.ipAddress;
            prefixLength = config.mgk.networking.subnet;
          }];
          routes = [{
            address = "0.0.0.0";
            prefixLength = 0;
            via = config.mgk.networking.gateway;
          }];
        };
      };
      
      # Configure default gateway and DNS
      networking.defaultGateway = config.mgk.networking.gateway;
      networking.nameservers = config.mgk.networking.dns;
      
      # Ensure the interface is brought up on boot
      systemd.network.enable = true;
      systemd.network.networks."10-${config.mgk.networking.interface}" = {
        name = config.mgk.networking.interface;
        networkConfig = {
          DHCP = "no";
          LinkLocalAddressing = "no";
        };
        address = [
          "${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet}"
        ];
        routes = [
          { routeConfig = { Gateway = config.mgk.networking.gateway; }; }
        ];
      };
    }
    
    # Only add NetworkManager connection if NetworkManager is enabled
    (mkIf config.networking.networkmanager.enable {
      # Configure NetworkManager to manage our connection
      networking.networkmanager.ethernet.macAddress = "preserve";
      networking.networkmanager.unmanaged = [];
      
      # Add a NetworkManager connection profile
      networking.networkmanager.connections = {
        "${config.mgk.networking.interface}" = {
          connection = {
            id = "LAN";
            type = "802-3-ethernet";
            uuid = builtins.substring 0 8 (builtins.hashString "md5" "LAN-${config.mgk.networking.interface}");
            interface-name = config.mgk.networking.interface;
          };
          ipv4 = {
            method = "manual";
            address1 = "${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet},${config.mgk.networking.gateway}";
            dns = concatStringsSep ";" config.mgk.networking.dns;
            dns-search = "";
            dns-priority = 0;
          };
          ipv6.method = "ignore";
        };
      };
    })
  ];
}
