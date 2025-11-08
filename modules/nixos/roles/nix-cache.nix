# /modules/nixos/roles/nix-cache.nix
#
# This role defines the identity of a machine as a Nix Binary Cache server.
# Also Note, this postgresql settings are based upon 8GB of RAM.
{ inputs, pkgs, lib, ... }:

let
  # MinIO S3 configuration for Attic
  minioSecretsDir = ../../../hosts/nix-cache/secrets/minio;
  minioCredentials = lib.splitString "\n" (builtins.readFile "${minioSecretsDir}/root-credentials");
  minioAccessKey = lib.removePrefix "MINIO_ROOT_USER=" (lib.elemAt minioCredentials 0);
  minioSecretKey = lib.removePrefix "MINIO_ROOT_SECRET=" (lib.elemAt minioCredentials 1);

  # Package the attic-create-minio-bucket script
  attic-create-minio-bucket-pkg = pkgs.writeShellApplication {
    name = "attic-create-minio-bucket";
    runtimeInputs = with pkgs; [ coreutils minio-client ];
    text = builtins.readFile ../../../lib/scripts/attic-create-minio-bucket;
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

  # Create persistent MinIO credentials file
  # Copy from git-stored secrets to persistent location
  environment.etc."minio/credentials".text = builtins.readFile "${minioSecretsDir}/root-credentials";

  # Link persistent credentials to runtime location
  mgk.persistence.links = [
    {
      destination = "/etc/minio/credentials";
      source = "/persist/etc/minio/credentials";
    }
  ];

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
        access_key_id = minioAccessKey;
        secret_access_key = minioSecretKey;
      };
    };
  };

  # Define the one-shot service to create the MinIO bucket.
  systemd.services.attic-create-bucket = {
    description = "Create Attic bucket in MinIO";
    script = "${attic-create-minio-bucket-pkg}/bin/attic-create-minio-bucket -v";
    serviceConfig = {
      Type = "oneshot";
      # Only run if the bucket doesn't exist
      ConditionPathExists = "!/var/lib/atticd/attic-bucket-created";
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
