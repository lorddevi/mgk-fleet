{ pkgs, ... }:

{
  # Enable the PostgreSQL service
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql-16;
  };

  # Configure PostgreSQL for production use
  services.postgresql.settings = {
    # Connection settings
    max_connections = 200;

    # Memory settings
    shared_buffers = "256MB";
    effective_cache_size = "1GB";
    work_mem = "4MB";
    maintenance_work_mem = "64MB";

    # Checkpoint settings
    wal_buffers = "16MB";
    checkpoint_completion_target = 0.9;

    # Logging
    logging_collector = on;
    log_directory = "log";
    log_filename = "postgresql-%Y-%m-%d_%H%M%S.log";
    log_min_duration_statement = 1000;  # Log queries taking longer than 1 second

    # Replication (for future use)
    max_wal_senders = 3;
  };

  # Ensure PostgreSQL port is open in firewall
  networking.firewall.allowedTCPPorts = [ 5432 ];

  # Create a dedicated user for Attic
  services.postgresql.ensureUsers = [
    {
      name = "attic";
      ensurePermissions = {
        "DATABASE \"attic\"" = "ALL PRIVILEGES";
      };
    }
  ];

  # Ensure the attic database exists
  services.postgresql.ensureDatabases = [ "attic" ];

  # PostgreSQL needs to start before Attic
  systemd.services.atticd.wants = [ "postgresql.service" ];
  systemd.services.atticd.after = [ "postgresql.service" ];
}
