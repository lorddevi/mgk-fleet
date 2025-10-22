# /modules/home-manager/common/attic-admin.nix
#
# This module declaratively configures the user to act as an
# administrator for the Attic cache.

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  # Define the path to the admin token secret
  adminTokenFile = inputs.self + "/secrets/attic/nix-cache_master_ld.token";

  # TODO: Abstract these into proper options later
  serverName = "nix-cache";
  serverEndpoint = "http://10.1.0.29:8080";
in
{
  # Only generate the config file if the admin token actually exists.
  # This prevents errors on a fresh checkout of the repository.
  home.file.".config/attic/config.toml" = lib.mkIf (builtins.pathExists adminTokenFile) {
    text = ''
      default-server = "${serverName}"

      [servers.${serverName}]
      endpoint = "${serverEndpoint}"
      token = "${lib.strings.trim (builtins.readFile adminTokenFile)}"
    '';
  };
}
