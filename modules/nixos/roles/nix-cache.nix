# /modules/nixos/roles/nix-cache.nix
#
# This role defines the identity of a machine as a Nix Binary Cache server.
# Also Note, this postgresql settings are based upon 8GB of RAM.
{ inputs, pkgs, lib, hostName, config, ... }:

let
  # Package the attic-create-minio-bucket script
  attic-create-minio-bucket-pkg = pkgs.writeShellApplication {
    name = "attic-create-minio-bucket";
    runtimeInputs = with pkgs; [ coreutils glibc minio-client minio ];
    text = builtins.readFile ../../../lib/systemd/bootstrap-one-shots/attic-create-minio-bucket;
  };
in
{
  imports = [
    # Import the service profile that configures the attic daemon.
    ../profiles/services/attic-server.nix

    # Import the PostgreSQL server profile for database backend
    ../profiles/services/postgresql-server.nix

    # Import the Minio server profile for s3 backend
    ../profiles/services/minio-server.nix
  ];

  ## Configure PostgreSQL for Attic
  services.postgresql.settings = {
    shared_buffers = "2GB";
    effective_cache_size = "4GB";
    work_mem = "8MB";
  };

  services.postgresql = {
  initialScript = pkgs.writeText "backend-initScript" ''
    CREATE ROLE atticd WITH LOGIN PASSWORD 'atticd' CREATEDB;
    CREATE DATABASE atticd;
    ALTER DATABASE atticd OWNER TO atticd;
  '';
  };

  # Override Attic defaults to use PostgreSQL + S3 with MinIO
  # Note: credentials are configured in systemd override below
  services.atticd.settings = {
    # Override database to use PostgreSQL instead of SQLite
    database = {
      url = "postgresql:///atticd";
    };

    # Override storage to use S3 with MinIO instead of local storage
    # Credentials will be provided via systemd EnvironmentFile
    storage = {
      type = "s3";
      region = "uwutumno";
      bucket = "attic";
      endpoint = "http://127.0.0.1:9000";
    };
  };

  # Create a service to extract MinIO credentials and provide them to atticd
  # This runs after minio.service and before atticd.service
  systemd.services.minio-credentials-helper = {
    description = "Extract MinIO credentials for Attic";
    before = [ "atticd.service" ];
    after = [ "minio.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      # This script will be executed at runtime when the service starts
      # It reads the sops-encrypted credentials and extracts them
      ExecStart = pkgs.writeScript "extract-minio-credentials" ''
        #!${pkgs.bash}/bin/bash
        set -euo pipefail

        # Find the sops-encrypted file
        # It will be at /run/secrets/minio-credentials when the service runs
        CREDENTIALS_FILE="/run/secrets/minio-credentials"

        # Parse MINIO_ROOT_USER and MINIO_ROOT_SECRET
        MINIO_ACCESS_KEY=$(grep '^MINIO_ROOT_USER=' "$CREDENTIALS_FILE" | cut -d= -f2)
        MINIO_SECRET_KEY=$(grep '^MINIO_ROOT_SECRET=' "$CREDENTIALS_FILE" | cut -d= -f2)

        # Write to environment file for atticd
        mkdir -p /run/attic
        cat > /run/attic/minio-credentials.env << EOF
        MINIO_ACCESS_KEY=$MINIO_ACCESS_KEY
        MINIO_SECRET_KEY=$MINIO_SECRET_KEY
        EOF

        chmod 600 /run/attic/minio-credentials.env
      '';
    };
  };

  # Override atticd service to use the extracted credentials
  # We'll use Environment instead of EnvironmentFile to avoid conflicts
  systemd.services.atticd.serviceConfig.Environment = [
    "MINIO_ACCESS_KEY_FILE=/run/secrets/minio-credentials"
    "MINIO_SECRET_KEY_FILE=/run/secrets/minio-credentials"
  ];

  # Define the one-shot service to create the MinIO bucket.
  systemd.services.attic-create-bucket = {
    description = "Create Attic bucket in MinIO";
    serviceConfig = {
      Type = "oneshot";
      # Only run if the bucket doesn't exist
      ConditionPathExists = "!/persist/etc/minio/attic-bucket-created";
      # Set PATH to include minio-client, getent, grep, and other required tools
      Environment = [
        "PATH=${lib.makeBinPath [ pkgs.minio-client pkgs.unixtools.getent pkgs.gnugrep pkgs.coreutils ]}"
      ];
      ExecStart = "${attic-create-minio-bucket-pkg}/bin/attic-create-minio-bucket -v";
    };
    after = [ "network-online.target" "minio.service" ];
    wants = [ "network-online.target" "minio.service" ];
  };

  # Enable the bucket creation service
  systemd.targets.multi-user.wants = [ "attic-create-bucket.service" ];

  # Ensure services start in correct order to avoid race conditions
  # 1. PostgreSQL first (database)
  # 2. MinIO second (S3 storage)
  # 3. MinIO credentials helper (extract credentials for Attic)
  # 4. Atticd last (application)
  systemd.services.atticd.wants = [ "postgresql.target" "minio.service" "minio-credentials-helper.service" ];
  systemd.services.atticd.after = [ "postgresql.target" "minio.service" "minio-credentials-helper.service" ];
}
