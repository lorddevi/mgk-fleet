# /hosts/nix-cache/nix-daemon.nix
{
  # Configure a much longer GC schedule for the cache server.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 180d";
  };
}
