# /modules/nixos/profiles/attic.nix
#
# Configures the Attic cache server and its PostgreSQL database.

{
  config,
  pkgs,
  ...
}:

let
  # For now, we generate a key and store it unencrypted. This is a temporary
  # measure. The key will be managed by sops-nix in the future.
  atticKey = pkgs.runCommand "attic-key" { } ''
    mkdir -p $out
    ${pkgs.attic}/bin/attic keygen \
      --private-key-file $out/attic-private.key \
      --public-key-file $out/attic-public.key
  '';
in
{
  # --- Attic Server Configuration ---
  services.attic = {
    enable = true;
    server = {
      listen = "[::]:8080";
      apiEndpoint = "http://nix-cache.local:8080";
      databaseUrlFile = config.sops.secrets.attic_db_url.path;
      signingKeyFile = "${atticKey}/attic-private.key";
      garbageCollection = {
        schedule = "daily";
        # Keep all caches for a long time on the server
        defaultRetentionPeriod = "180d";
      };
    };

    # Configure pull-through caching from the official NixOS cache
    upstreams.cache_nixos_org = {
      url = "https://cache.nixos.org";
      # We can use the default NixOS public key
      publicKey = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
    };
  };

  # --- PostgreSQL Database for Attic ---
  services.postgresql = {
    enable = true;
    ensureUsers = [
      {
        name = "attic";
        ensureDBs = [ "attic" ];
      }
    ];
    initialScript = pkgs.writeText "attic-init.sql" ''
      GRANT ALL PRIVILEGES ON DATABASE attic TO attic;
    '';
  };

  # --- Sops secret for the database URL ---
  # This allows Attic to connect to the database without hardcoding passwords.
  sops.secrets.attic_db_url = {
    owner = config.services.attic.user;
    content = "postgres://attic:@/attic?host=/run/postgresql";
  };

  # --- Networking ---
  # We will handle the firewall rule in a separate firewall module later.
  # For now, this is a placeholder for what will be needed.
  # networking.firewall.allowedTCPPorts = [ 8080 ];

  # --- Public Key for Clients ---
  # This makes the public key available for other hosts to use.
  # We will create a file that clients can reference.
  environment.etc."attic/public-key".source = "${atticKey}/attic-public.key";
}
