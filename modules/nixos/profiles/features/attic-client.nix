# /modules/nixos/profiles/features/attic-client.nix
#
# This feature configures the host to use the local Attic cache server.

{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  # TODO: This is hardcoded for now. In the future, this should be
  # dynamically determined or set from a central configuration point.
  localCacheUrl = "http://10.1.0.29:8080/master";
  localCachePubKeyFile = inputs.self + "/secrets/attic/nix-cache_master.pub";

  officialCacheUrl = "https://cache.nixos.org/";
  officialCachePubKey = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
in
{
  # Unconditionally configure the substituters for all hosts with this feature.
  nix.settings = {
    substituters = lib.mkForce [ localCacheUrl officialCacheUrl ];
    trusted-public-keys = lib.mkForce [ (lib.strings.trim (builtins.readFile localCachePubKeyFile)) officialCachePubKey ];
  };

  environment.systemPackages = with pkgs; [
    attic-client
  ];
}
