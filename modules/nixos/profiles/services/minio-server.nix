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
  # Enable the MinIO service
  # Using deprecated accessKey/secretKey to work with git repo secrets
  # The newer rootCredentialsFile requires file existence at build time
  services.minio = {
    enable = true;
    listenAddress = ":9000";
    consoleAddress = ":9001";
    region = "uwutumno";
    browser = false;  # Disable web UI as requested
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
}
