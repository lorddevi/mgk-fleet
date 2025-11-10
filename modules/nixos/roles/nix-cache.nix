# /modules/nixos/roles/nix-cache.nix
#
# This role defines the identity of a machine as a Nix Binary Cache server.
# Also Note, this postgresql settings are based upon 8GB of RAM.
{ inputs, pkgs, lib, hostName, config, ... }:

let
  # Get MinIO credentials from the minio-server profile
  minioCredentials = config.mgk.services.minio.credentials;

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
  services.atticd.settings = {
    # Override database to use PostgreSQL instead of SQLite
    database = {
      url = "postgresql:///atticd";
    };

    # Override storage to use S3 with MinIO instead of local storage
    storage = {
      type = "s3";
      region = "uwutumno";
      bucket = "attic";
      endpoint = "http://127.0.0.1:9000";
      credentials = {
        access_key_id = minioCredentials.accessKey;
        secret_access_key = minioCredentials.secretKey;
      };
    };
  };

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
  # 3. Atticd last (application)
  systemd.services.atticd.wants = [ "postgresql.target" "minio.service" ];
  systemd.services.atticd.after = [ "postgresql.target" "minio.service" ];
}
