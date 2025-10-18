# /modules/nixos/profiles/services/attic-server.nix
#
# This profile configures the Attic server daemon (atticd).

{
  config,
  pkgs,
  lib,
  inputs,
  hostName,
  ...
}:

{
  options.mgk.services.attic.secretFile = lib.mkOption {
    type = lib.types.path;
    default = "${inputs.self}/hosts/${hostName}/secrets/attic/attic-server.jwt";
    description = "The path to the HS256 JWT secret file for the Attic server.";
  };

  config = {
    # Enable the Attic daemon service.
    services.atticd.enable = true;

    # Create a static user and group for the atticd service.
    users.users.atticd = {
      isSystemUser = true;
      group = "atticd";
    };
    users.groups.atticd = {};

    # Create the environment file for the atticd service in a clean namespace.
    environment.etc."attic/atticd.env" = {
      text = "ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64=${builtins.readFile config.mgk.services.attic.secretFile}";
      user = "atticd";
      group = "atticd";
      mode = "0400";
    };

    # Point the Attic daemon service to the environment file.
    services.atticd.environmentFile = "/etc/attic/atticd.env";

    # Configure the server settings.
    services.atticd.settings = {
      # Listen on all interfaces on port 8080.
      listen = "[::]:8080";
      # Configure the database backend.
      database = {
        type = "sqlite";
        path = "/var/lib/atticd/atticd.db";
      };
      # Configure the storage backend.
      storage = {
        type = "local";
        path = "/var/lib/atticd";
      };
    };

    # Open port 8080 in the firewall for the Attic service.
    networking.firewall.allowedTCPPorts = [ 8080 ];

    # Ensure the attic client is available on the server for administration.
    environment.systemPackages = [ inputs.attic.packages.${pkgs.system}.attic ];
  };
}