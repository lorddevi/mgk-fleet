# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem by redirecting
# critical files and directories to /persist.

{ config, lib, ... }:

{
  config = {
    # 1. Persist SSH host keys via direct configuration
    services.openssh.hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      { path = "/persist/etc/ssh/ssh_host_rsa_key"; type = "rsa"; bits = 4096; }
    ];

    # 2. Persist other state via symlinks to /persist
    environment.etc = {
      "machine-id".source = "/persist/etc/machine-id";
      "NetworkManager/system-connections".source = "/persist/etc/NetworkManager/system-connections";
    };

    # 3. Ensure the target directories and files exist on the persistent volume.
    # systemd-tmpfiles creates these on boot if they are missing.
    systemd.tmpfiles.rules = [
      # Create directories for keys and connections
      "d /persist/etc/ssh 0755 root root -"
      "d /persist/etc/NetworkManager/system-connections 0700 root root -"
      # Create an empty machine-id file if it doesn't exist.
      # systemd-firstboot will then populate it on the first boot.
      "z /persist/etc/machine-id 0444 root root -"
    ];
  };
}
