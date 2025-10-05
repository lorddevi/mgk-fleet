# /modules/nixos/profiles/attic.nix
#
# Configures the Attic cache server.

{
  config,
  pkgs,
  ...
}:

{
  # This is the secret used to sign JWTs. It is temporarily hardcoded here.
  # In the future, this will be managed by sops-nix.
  # Command to generate: openssl rand -base64 64
  systemd.tmpfiles.rules = [
    "f /var/lib/attic/jwt-secret 0600 atticd atticd - ATTIC_SERVER_TOKEN_RS256_SECRET=\"YOUR_TEMPORARY_JWT_SECRET_CHANGE_ME_LATER_eG0SjR2o3s6v9y$B&E)H+MbQeThWmZq\""
  ];

  services.atticd = {
    enable = true;
    environmentFile = "/var/lib/attic/jwt-secret";
    settings = {
      listen = "[::]:8080";
      api-endpoint = "http://10.1.0.29:8080";
      database.url = "sqlite:///var/lib/attic/db.sqlite?mode=rwc";
      storage.type = "local";
      storage.path = "/var/lib/attic/storage";
      gc.default-retention-period = "180d";

      # Configure pull-through caching
      pull.upstream = {
        url = "https://cache.nixos.org";
        public-key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
      };
    };
  };
}
