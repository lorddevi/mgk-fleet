# /modules/home-manager/root/default.nix
{
  imports = [
    ../common/attic-admin.nix
  ];

  # This is the main entry point for the 'root' user's home-manager configuration.

  home.username = "root";
  home.homeDirectory = "/root";

  # Set the state version for home-manager.
  home.stateVersion = "24.05";

  # For now, just enable home-manager.
  programs.home-manager.enable = true;
}
