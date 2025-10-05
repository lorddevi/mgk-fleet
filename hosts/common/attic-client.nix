# /hosts/common/attic-client.nix
#
# Configures all hosts to use the local Attic cache server.

{
  config,
  lib,
  ...
}:

let
  localCacheUrl = "http://10.1.0.29:8080";
  localCachePubKey = "nix-cache.local:PLEASE_REPLACE_ME_WITH_THE_REAL_KEY_LATER"; # Placeholder
  officialCacheUrl = "https://cache.nixos.org/";
  officialCachePubKey = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
in
{
  # Set the substituters and trusted keys for all hosts.
  # This uses the clean fallback method we discussed.
  nix.settings = {
    substituters = [ localCacheUrl officialCacheUrl ];
    trusted-public-keys = [ localCachePubKey officialCachePubKey ];
  };
}
