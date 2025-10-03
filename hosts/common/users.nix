# /hosts/common/users.nix
{
  config,
  pkgs,
  lib,
  ...
}:
{
  # --- System Identity ---
  # Generate deterministic, unique IDs for the host based on its hostname.
  networking.hostId = lib.substring 0 8 (builtins.hashString "md5" config.networking.hostName);

  # --- Users ---
  users.users.ld = {
    isNormalUser = true;
    description = "Lord Devi";
    # Add user to wheel for sudo and networkmanager to manage networking.
    extraGroups = ["wheel" "networkmanager"];
    hashedPassword = "$6$eGg8DJw.xQmJkCIj$ctKcnEL7HoTr3J//MzODAM2vQEIqHHdxMH1tWyiCBryY/jjdgjVIlcU/KSAPlYQJkxprpNprmXlOXabBS/z4i/";
  };

  users.users.root = {
    hashedPassword = "$6$eGg8DJw.xQmJkCIj$ctKcnEL7HoTr3J//MzODAM2vQEIqHHdxMH1tWyiCBryY/jjdgjVIlcU/KSAPlYQJkxprpNprmXlOXabBS/z4i/";
  };

  # --- Shells ---
  # Set bash as the default shell for new users.
  users.defaultUserShell = pkgs.bash;
}
