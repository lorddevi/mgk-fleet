{ config, pkgs, lib, inputs, hostName, ... }:

let
  # Package the attic-config-server script, providing all its dependencies.
  attic-config-server-pkg = pkgs.writeShellApplication {
    name = "attic-config-server";
        runtimeInputs = with pkgs; [ coreutils gnugrep gawk curl attic-client attic-server ];
    text = builtins.readFile ../../../../lib/systemd/bootstrap-one-shots/attic-config-server;
  };
in
{
  options.mgk.services.attic.secretFile = lib.mkOption {
    type = lib.types.path;
    default = "/run/secrets/attic-jwt";
    description = "The path to the RS256 JWT secret file for the Attic server (from sops-nix).";
  };

  config = {
    # Configure sops-secrets for Attic JWT
    # sops-nix will use the path_regex rules from .sops.yaml to find the file
    sops.secrets."attic-jwt" = {
      mode = "0400";
    };

    # Define the one-shot bootstrap service for Attic configuration.
    systemd.services.attic-bootstrap = {
      description = "Initial bootstrap for the Attic server";
      script = "${attic-config-server-pkg}/bin/attic-config-server -v";
        serviceConfig = {
          Type = "oneshot";
          # Only run if the admin token doesn't exist, using the new name format.
          ConditionPathExists = "!/persist/etc/attic/${hostName}_master_ld.token";
          Environment = [
            "HOME=/root"
            "HOSTNAME=${hostName}"
          ];
        };
      after = [ "network-online.target" "atticd.service" "zfs-mount.service" ];
      wants = [ "network-online.target" "atticd.service" "zfs-mount.service" ];
    };

    # Enable the bootstrap service by adding it to the multi-user target.
    systemd.targets.multi-user.wants = [ "attic-bootstrap.service" ];

    # Enable the Attic daemon service.
    services.atticd.enable = true;
    services.atticd.package = pkgs.attic-server; # Explicitly set the package

    # Create a static user and group for the atticd service.
    users.users.atticd = {
      isSystemUser = true;
      group = "atticd";
    };

    users.groups.atticd = {};

    # Create a service to set up the environment file for atticd
    # This runs before atticd.service to prepare the JWT environment file
    systemd.services.attic-jwt-setup = {
      description = "Set up Attic JWT environment file";
      before = [ "atticd.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        # Read the JWT from the sops-encrypted file and write to env file
        ExecStart = pkgs.writeScript "setup-attic-jwt" ''
          #!${pkgs.bash}/bin/bash
          set -euo pipefail

          # Read the JWT file (decrypted by sops-nix at runtime)
          JWT_FILE="/run/secrets/attic-jwt"

          # Write to environment file for atticd
          mkdir -p /etc/attic
          echo "ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=$(cat "$JWT_FILE" | tr -d '\n')" > /etc/attic/atticd.env

          chmod 600 /etc/attic/atticd.env
        '';
      };
    };

    # Override atticd service to wait for JWT setup
    systemd.services.atticd.wants = [ "attic-jwt-setup.service" ];

    # Point the Attic daemon service to the environment file.
    services.atticd.environmentFile = "/etc/attic/atticd.env";

    # Configure the server settings with sensible defaults
    services.atticd.settings = {
      # Listen on all interfaces on port 8080.
      listen = lib.mkDefault "[::]:8080";

      # Configure the database backend.
      # Use SQLite by default (can be overridden in role files to use PostgreSQL)
      database = lib.mkDefault {
        type = "sqlite";
        path = "/var/lib/atticd/atticd.db";
      };

      # Configure the storage backend.
      # Use local storage by default (can be overridden in role files to use S3)
      storage = lib.mkDefault {
        type = "local";
        path = "/var/lib/atticd";
      };
    };

    # Open port 8080 in the firewall for the Attic service.
    networking.firewall.allowedTCPPorts = [ 8080 ];

    # Ensure the attic client is available on the server for administration.
    environment.systemPackages = with pkgs; [
      attic-client
      attic-server
    ];

    # Declaratively create the symlink for the admin token on every boot.
    systemd.tmpfiles.rules = [

      "L /etc/attic/${hostName}_master_ld.token - - - - /persist/etc/attic/${hostName}_master_ld.token"

    ];

  };
}
