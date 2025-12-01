# /hosts/orthanc/default.nix
#
# This is the main configuration file for the host 'orthanc'.
# It imports all the necessary modules and provides host-specific settings.

{ config, pkgs, lib, ... }:

{
  imports = [
    # Import the common configuration shared by all hosts.
    ../common/default.nix

    # This machine IS a common server.
    ../../modules/nixos/roles/common.nix

    # Import the hardware-specific disk configuration for this host.
    ./disk.nix
  ];

  # --- Host-specific Networking ---
  # Provide the specific values for the network profile module.
  mgk.networking = {
    interface = "enp7s0";
    ipAddress = "10.1.0.4";
    subnet = 24;
    gateway = "10.1.0.1";
    dns = [ "1.1.1.1" ];
  };

  # --- Home Manager ---
  # Enable home-manager and tell it which users to manage.
  home-manager.users = {
    ld = import ../../modules/home-manager/ld/default.nix;
    root = import ../../modules/home-manager/root/default.nix;
  };

  # --- System Settings ---
  boot.loader.grub.efiInstallAsRemovable = true;
  boot.loader.grub.devices = [ "/dev/nvme0n1" "/dev/nvme1n1" ];
  boot.loader.efi.canTouchEfiVariables = false;
  networking.hostName = "orthanc";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions,
  # are derived. It's required and should be updated periodically.
  system.stateVersion = "24.05";

  # Set the machine-id from sops-encrypted secrets.yaml
  sops.secrets."machine-id" = {
    sopsFile = ./secrets/machine-id.yaml;
    key = "machine_id";
    mode = "0400";
  };
  environment.etc."machine-id".text = config.sops.secrets."machine-id".path;
}
