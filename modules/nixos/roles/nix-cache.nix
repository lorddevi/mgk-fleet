# /modules/nixos/roles/nix-cache.nix
#
# This role defines the identity of a machine as a Nix Binary Cache server.
#{ pkgs, ... }:

{
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    # Import the service profile that configures the attic daemon.
    ../profiles/services/attic-server.nix

    # Import the PostgreSQL server profile for database backend
    ../profiles/services/postgresql-server.nix
  ];

  ## Configure PostgreSQL for Attic
  services.postgresql = {
  initialScript = pkgs.writeText "backend-initScript" ''
    CREATE ROLE atticd WITH LOGIN PASSWORD 'atticd' CREATEDB;
    CREATE DATABASE atticd;
    ALTER DATABASE atticd OWNER TO atticd;
  '';
  };
  
  # Configure Attic to use PostgreSQL database
  services.atticd.settings = {
    database = {
      #url = "postgres://atticd:atticd@localhost:5432/atticd";
      #url = "postgresql://atticd:atticd@%2Frun%2Fpostgresql/atticd";
      url = "postgresql:///run/postgresql/atticd";
    };
  };

  # Ensure PostgreSQL starts before Atticd to avoid race conditions
  # Use .target instead of .service for more robust dependency handling
  systemd.services.atticd.wants = [ "postgresql.target" ];
  systemd.services.atticd.after = [ "postgresql.target" ];
}
