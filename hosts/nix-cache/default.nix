{
  imports = [
    # Import the common configuration shared by all hosts.
    ../common/default.nix

    # Import the hardware-specific disk configuration for this host.
    ./disk.nix

    # Import shared profiles.
    ../../modules/nixos/profiles/ssh.nix
    ../../modules/nixos/profiles/network.nix
    ../../modules/nixos/profiles/root-disk-profile.nix
    ../../modules/nixos/profiles/persistence.nix

    # Import the Attic server profile.
    ../../modules/nixos/profiles/attic-server.nix

    # Import host-specific overrides
    ./nix-daemon.nix
  ];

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
  home-manager.users = {
    ld = import ../../modules/home-manager/ld/default.nix;
    root = import ../../modules/home-manager/root/default.nix;
  };

  # --- System Settings ---
  boot.loader.grub.device = "nodev";
  boot.loader.efi.canTouchEfiVariables = true;
  networking.hostName = "nix-cache";

  # Set the machine-id from a local file.
  environment.etc."machine-id".text = builtins.readFile ./machine-id;

  system.stateVersion = "24.05";
}