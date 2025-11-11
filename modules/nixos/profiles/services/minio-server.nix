{ config, lib, inputs, pkgs, hostName, ... }:
{
  options.mgk.services.minio.credentials = lib.mkOption {
    type = lib.types.attrs;
    default = {
      # These will be populated at runtime from the rootCredentialsFile
      # They're used by other modules that depend on MinIO credentials
      accessKey = "dummy";
      secretKey = "dummy";
    };
    description = "MinIO credentials (populated at runtime from rootCredentialsFile)";
    readOnly = true;
  };

  config = {
    # Configure sops-secrets for MinIO credentials
    # sops-nix will use the path_regex rules from .sops.yaml to find the file
    sops.secrets."minio-credentials" = {
      mode = "0400";
    };

    # Enable the MinIO service
    # Using rootCredentialsFile (non-deprecated) with sops-nix
    services.minio = {
      enable = true;
      listenAddress = ":9000";
      consoleAddress = ":9001";
      region = "uwutumno";
      browser = false;
      # Use rootCredentialsFile instead of accessKey/secretKey to avoid deprecation warnings
      rootCredentialsFile = config.sops.secrets."minio-credentials".path;
    };

    # Create tmpfiles rules
    systemd.tmpfiles.rules = [
      "d /var/lib/minio/data 0755 minio minio -"
    ];

    # Install MinIO client for bucket management
    environment.systemPackages = with pkgs; [
      minio-client
    ];

    # The minio service will create /etc/minio/credentials from rootCredentialsFile
    # We don't need to manually create it

    # Link persistent credentials to runtime location
    #mgk.persistence.links = [
    #  {
    #    destination = "/etc/minio/credentials";
    #    source = "/persist/etc/minio/credentials";
    #  }
    #];
  };
}
