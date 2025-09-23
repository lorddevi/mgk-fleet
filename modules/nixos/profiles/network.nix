# /modules/nixos/profiles/network.nix
#
# Enables and configures NetworkManager and defines the content for a declarative
# static IP profile. It no longer places the file, but makes its content
# available via a new option for other modules to use.

{ config, lib, pkgs, ... }:

let
  # Generate the content of the LAN connection profile as a string.
  lanProfileContent = ''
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
in
{
  # --- Define Custom Options ---
  options = {
    mgk.networking = {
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

    # Internal option to pass the profile content to other modules.
    mgk.networking.internal.lanProfileContent = lib.mkOption {
      type = lib.types.lines;
      internal = true;
      readOnly = true;
      default = lanProfileContent;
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

    # Set system-wide DNS. NetworkManager will also set DNS from the profile,
    # but this provides a consistent /etc/resolv.conf.
    networking.nameservers = config.mgk.networking.dns;
  };
}
