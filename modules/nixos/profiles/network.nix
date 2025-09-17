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
    # Use NetworkManager for all networking
    networking.networkmanager = {
      enable = true;
      # Don't manage the interface directly, we'll do that with the connection
      unmanaged = [ "interface-name:${config.mgk.networking.interface}" ];
    };
    
    # Disable other network management
    networking.useNetworkd = false;
    systemd.network.enable = false;
    networking.useDHCP = false;
    
    # Configure the network interface with static IP
    networking.interfaces.${config.mgk.networking.interface} = {
      useDHCP = false;
      ipv4.addresses = [{
        address = config.mgk.networking.ipAddress;
        prefixLength = config.mgk.networking.subnet;
      }];
      ipv4.routes = [{
        address = "0.0.0.0";
        prefixLength = 0;
        via = config.mgk.networking.gateway;
      }];
    };
    
    # Set the default gateway and DNS
    networking.defaultGateway = config.mgk.networking.gateway;
    networking.nameservers = config.mgk.networking.dns;
    
    # Create a NetworkManager connection profile
    systemd.services.networkmanager-connection = {
      description = "Create NetworkManager connection for ${config.mgk.networking.interface}";
      wantedBy = [ "network.target" ];
      after = [ "NetworkManager.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = ''
          ${pkgs.networkmanager}/bin/nmcli connection add \
            type ethernet \
            con-name "LAN" \
            ifname ${config.mgk.networking.interface} \
            ipv4.method manual \
            ipv4.addresses ${config.mgk.networking.ipAddress}/${toString config.mgk.networking.subnet} \
            ipv4.gateway ${config.mgk.networking.gateway} \
            ipv4.dns "${lib.concatStringsSep ";" config.mgk.networking.dns}" \
            ipv6.method disabled \
            connection.autoconnect yes
        '';
        ExecStop = ''
          ${pkgs.networkmanager}/bin/nmcli connection delete "LAN" || true
        '';
      };
    };
  };
}
