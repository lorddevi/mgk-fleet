# /modules/nixos/profiles/attic.nix
#
# Configures the Attic cache server.

{
  config,
  pkgs,
  ...
}:

{
  # The environment file contains the JWT secret for signing tokens.
  systemd.tmpfiles.rules = [
    "f /var/lib/attic/atticd.env 0600 atticd atticd - ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64=\"MWZlNmYyZWEtY2U5Ny00YjQ4LWIxYjItM2I2YjQxN2I0YjQxDQo=\""
  ];

  services.atticd = {
    enable = true;
    environmentFile = "/var/lib/attic/atticd.env";
    settings = {
      listen = "[::]:8080";
      api-endpoint = "http://10.1.0.29:8080";
      database.url = "sqlite:///var/lib/attic/db.sqlite?mode=rwc";
      storage.type = "local";
      storage.path = "/var/lib/attic/storage";
      garbage-collection.default-retention-period = "180d";

      chunking = {
        nar-size-threshold = 65536; # 64 KiB
        min-size = 16384; # 16 KiB
        avg-size = 65536; # 64 KiB
        max-size = 262144; # 256 KiB
      };
    };
  };

  # The public key of the server, for clients to use.
  # This is a placeholder and will be populated manually after the first deploy.
  # A better solution will be implemented with sops-nix later.
  environment.etc."attic-public.key".text = "PLEASE_POPULATE_ME_MANUALLY";
}