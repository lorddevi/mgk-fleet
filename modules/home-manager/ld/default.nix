# /modules/home-manager/ld/default.nix
{
  imports = [
    ../common/attic-admin.nix
  ];

  # This is the main entry point for the 'ld' user's home-manager configuration.
  # We will add packages and dotfiles here later.

  home.username = "ld";
  home.homeDirectory = "/home/ld";

  # Set the state version for home-manager.
  home.stateVersion = "24.05";

  # For now, just enable home-manager.
  programs.home-manager.enable = true;
}
