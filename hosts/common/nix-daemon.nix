# /hosts/common/nix-daemon.nix
{
  # --- Nix Settings ---
  # Enable flakes and the new nix command on the deployed systems.
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Configure automatic garbage collection to keep the system clean.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
