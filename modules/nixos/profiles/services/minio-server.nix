{ config, pkgs, lib, hostName, ... }:

let
  # MinIO configuration
  minioConfig = {
    address = ":9000";
    consoleAddress = ":9001";
  };
in
{
  # Install MinIO
  environment.systemPackages = with pkgs; [ minio ];

  # MinIO service
  systemd.services.minio = {
    description = "MinIO Object Storage Server";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";
      User = "minio";
      Group = "minio";
      ExecStart = "${pkgs.minio}/bin/minio server --config-dir /etc/minio ${lib.escapeShellArgs minioConfig.address} /var/lib/minio/data";
      ExecStartPre = "${pkgs.minio}/bin/minio server --config-dir /etc/minio --create-bucket ${lib.escapeShellArgs minioConfig.address} /var/lib/minio/data";
      ExecStop = "${pkgs.coreutils}/bin/kill -SIGINT $MAINPID";
      Restart = "on-failure";
      RestartSec = 5;
      StandardOutput = "journal";
      StandardError = "journal";
      SyslogIdentifier = "minio";
      # Increase file descriptor limit for MinIO
      LimitNOFILE = 65536;
    };

    # Create necessary directories with correct permissions
    preStart = ''
      mkdir -p /var/lib/minio/data
      mkdir -p /etc/minio
      chmod 755 /var/lib/minio
      chmod 755 /etc/minio
    '';
  };

  # Create minio user and group
  users.users.minio = {
    isSystemUser = true;
    group = "minio";
    home = "/var/lib/minio";
    createHome = true;
  };
  users.groups.minio = {};

  # Open MinIO ports in firewall
  networking.firewall.allowedTCPPorts = [ 9000 9001 ];

  # MinIO needs to start before Attic
  systemd.services.atticd.wants = [ "minio.service" ];
  systemd.services.atticd.after = [ "minio.service" ];

  # Generate MinIO environment file with credentials
  environment.etc."minio/minio.env" = {
    text = ''
      # MinIO Root User (for initial setup)
      MINIO_ROOT_USER=${config.networking.hostName}-admin
      # Generate a random password
      MINIO_ROOT_PASSWORD=${pkgs.writeScript "minio-password" ''
        #!/bin/sh
        openssl rand -base64 32
      ''}
    '';
    mode = "0400";
    user = "minio";
    group = "minio";
  };
}
