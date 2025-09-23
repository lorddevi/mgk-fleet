# /hosts/common.nix
#
# This file contains settings that are shared across ALL hosts in the fleet.
# It's imported by each host's default.nix.

{ config, pkgs, lib, ... }:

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

  # --- System Identity ---
  # Generate deterministic, unique IDs for the host based on its hostname.
  networking.hostId = lib.substring 0 8 (builtins.hashString "md5" config.networking.hostName);
  environment.etc."machine-id".text =
    lib.substring 0 32 (builtins.hashString "sha256" config.networking.hostName);

  users.users.ld = {
    isNormalUser = true;
    description = "Lord Devi";
    # Add user to wheel for sudo and networkmanager to manage networking.
    extraGroups = [ "wheel" "networkmanager" ];
    hashedPassword = "$6$eGg8DJw.xQmJkCIj$ctKcnEL7HoTr3J//MzODAM2vQEIqHHdxMH1tWyiCBryY/jjdgjVIlcU/KSAPlYQJkxprpNprmXlOXabBS/z4i/";
  };

 users.users.root = {
    hashedPassword = "$6$eGg8DJw.xQmJkCIj$ctKcnEL7HoTr3J//MzODAM2vQEIqHHdxMH1tWyiCBryY/jjdgjVIlcU/KSAPlYQJkxprpNprmXlOXabBS/z4i/";
}; 

  # --- Shells & Core Packages ---
  # Set bash as the default shell for new users.
  users.defaultUserShell = pkgs.bash;

  boot.loader.grub.useOSProber = false;

  # Install some essential packages system-wide.
  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  # --- Network ---
  # Network configuration is handled in the network.nix profile
  # and in individual host configurations

  # --- Nix Settings ---
  # Note: hostId is configured per-host in each host's default.nix
  # to ensure uniqueness across the fleet

  # Enable flakes and the new nix command on the deployed systems.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Configure automatic garbage collection to keep the system clean.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
