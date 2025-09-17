# /hosts/common.nix
#
# This file contains settings that are shared across ALL hosts in the fleet.
# It's imported by each host's default.nix.

{ config, pkgs, ... }:

{
  # --- Localization ---
  # Set timezone to Eastern Time (St Augustine, FL).
  time.timeZone = "America/New_York";

  # Set the default locale.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # --- Users ---
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.efiInstallAsRemovable = true;
  boot.loader.efi.canTouchEfiVariables = false;

  users.users.ld = {
    isNormalUser = true;
    description = "Lord Devi";
    # Add user to wheel for sudo and networkmanager to manage networking.
    extraGroups = [ "wheel" "networkmanager" ];
  };

  # --- Shells & Core Packages ---
  # Set bash as the default shell for new users.
  users.defaultUserShell = pkgs.bash;

  # Install some essential packages system-wide.
  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  # --- Nix Settings ---
  # This is required for ZFS so that the host can be uniquely identified.
  # It must be a unique 4-byte hexadecimal string, and should not be the
  # same between different hosts.
  networking.hostId = "deadbeef";

  # Enable flakes and the new nix command on the deployed systems.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Configure automatic garbage collection to keep the system clean.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
