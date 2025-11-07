# /hosts/nix-cache/default.nix
#
# This is the main configuration file for the host 'nix-cache'.
# It imports all the necessary modules and provides host-specific settings.

{ config, pkgs, lib, ... }:

{
  imports = [
    # Import the common configuration shared by all hosts.
    ../common/default.nix

    # This machine IS a common server.
    ../../modules/nixos/roles/common.nix

    # This machine IS a binary cache server.
    ../../modules/nixos/roles/nix-cache.nix

    # Enable VirtualBox Guest Additions for this VM.
    ../../modules/nixos/profiles/features/virtualbox-guest.nix

    # Import the hardware-specific disk configuration for this host.
    ./disk.nix
  ];

  #services.postgresql = {
  #  enableTCPIP = true;
  #  initialScript = pkgs.writeText "backend-initScript" ''
  #    CREATE ROLE atticd WITH LOGIN PASSWORD 'atticd' CREATEDB;
  #    CREATE DATABASE atticd;
  #    ALTER DATABASE atticd OWNER TO atticd;
  #  '';
  #};

  # --- Host-specific Networking ---
  # Provide the specific values for the network profile module.
  mgk.networking = {
    interface = "enp0s3";
    ipAddress = "10.1.0.29";
    subnet = 24;
    gateway = "10.1.0.1";
    dns = [ "1.1.1.1" ];
  };

  # --- Home Manager ---
  # Enable home-manager and tell it which users to manage.
  # The actual configuration for each user is imported from the modules directory.
  #home-manager.users = {
  #  ld = import ../../modules/home-manager/ld/default.nix;
  #  root = import ../../modules/home-manager/root/default.nix;
  #};

  # --- System Settings ---
  boot.loader.grub.device = "nodev";
  boot.loader.efi.canTouchEfiVariables = true;
  networking.hostName = "nix-cache";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions,
  # are derived. It's required and should be updated periodically.
  system.stateVersion = "24.05";

  # Set the machine-id from a local file.
  environment.etc."machine-id".text = builtins.readFile ./secrets/machine-id;

  environment.systemPackages = with pkgs; [
    attic-server
    attic-client
  ];
}
