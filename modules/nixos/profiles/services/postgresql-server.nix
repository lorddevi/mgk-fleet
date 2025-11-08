{ pkgs, lib, ... }:

{
  # Enable the PostgreSQL service
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql;
  };

  # Configure PostgreSQL for production use
  services.postgresql.settings = {
    # Connection settings
    max_connections = lib.mkDefault 200;

    # Memory settings
    shared_buffers = lib.mkDefault "256MB";
    effective_cache_size = lib.mkDefault "1GB";
    work_mem = lib.mkDefault "4MB";
    maintenance_work_mem = lib.mkDefault "64MB";

    # Checkpoint settings
    wal_buffers = lib.mkDefault "16MB";
    checkpoint_completion_target = lib.mkDefault 0.9;
    #full_page_writes = false;

    # Logging
    logging_collector = true;
    log_directory = "log";
    log_filename = "postgresql-%Y-%m-%d_%H%M%S.log";
    log_min_duration_statement = 1000;  # Log queries taking longer than 1 second

    # Replication (for future use)
    max_wal_senders = lib.mkDefault 3;
  };

  # Ensure PostgreSQL port is open in firewall
  # networking.firewall.allowedTCPPorts = [ 5432 ];
}
