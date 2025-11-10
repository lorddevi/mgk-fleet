{ config, lib, inputs, pkgs, hostName, ... }:

let
  # Path to MinIO secrets directory
  # Follows pattern: hosts/<hostname>/secrets/<service>/
  # Use a relative path so it reads from the local git repo, not the Nix store
  minioSecretsDir = ../../../../hosts/${hostName}/secrets/minio;

  # Read and parse the credentials file
  minioCredentials = lib.splitString "\n" (builtins.readFile "${minioSecretsDir}/root-credentials");
  minioAccessKey = lib.removePrefix "MINIO_ROOT_USER=" (lib.elemAt minioCredentials 0);
  minioSecretKey = lib.removePrefix "MINIO_ROOT_SECRET=" (lib.elemAt minioCredentials 1);
in
{
  options.mgk.services.minio.credentials = lib.mkOption {
    type = lib.types.attrs;
    default = {
      accessKey = minioAccessKey;
      secretKey = minioSecretKey;
    };
    description = "MinIO credentials parsed from secrets directory";
    readOnly = true;
  };

  config = {
    # Enable the MinIO service
    # Using deprecated accessKey/secretKey to work with git repo secrets
    # The newer rootCredentialsFile requires file existence at build time
    services.minio = {
      enable = true;
      listenAddress = ":9000";
      consoleAddress = ":9001";
      region = "uwutumno";
      browser = false;
      accessKey = minioAccessKey;
      secretKey = minioSecretKey;
      dataDir = [ "/var/lib/minio/data" ];
    };

    # Create tmpfiles rules
    systemd.tmpfiles.rules = [
      "d /var/lib/minio/data 0755 minio minio -"
    ];

    # Install MinIO client for bucket management
    environment.systemPackages = with pkgs; [
      minio-client
    ];

    # Set up persistent credentials file
    # This is needed for bucket creation scripts
    environment.etc."minio/credentials".text = builtins.readFile "${minioSecretsDir}/root-credentials";

    # Link persistent credentials to runtime location
    #mgk.persistence.links = [
    #  {
    #    destination = "/etc/minio/credentials";
    #    source = "/persist/etc/minio/credentials";
    #  }
    #];
  };
}
