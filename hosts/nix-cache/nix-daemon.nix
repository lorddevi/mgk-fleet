# /hosts/nix-cache/nix-daemon.nix
{
  lib,
  ...
}:
{
  # Configure a much longer GC schedule for the cache server.
  # Use mkForce to override the common setting.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 180d";
  };
}
