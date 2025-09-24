# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem.

{ config, lib, pkgs, ... }:

{
  config = {
    # 1. Persist SSH host keys via direct configuration
    services.openssh.hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      { path = "/persist/etc/ssh/ssh_host_rsa_key"; type = "rsa"; bits = 4096; }
    ];

    # 2. Generate a deterministic, persistent machine-id for each host.
    environment.etc."machine-id".text =
      lib.substring 0 32 (builtins.hashString "sha256" config.networking.hostName);

    # 3. Ensure directories for junk-drawer persistence exist.
    systemd.tmpfiles.rules = [
      "d /persist/etc/ssh 0755 root root -"
    ];

    # 4. NetworkManager connections are now persisted via a dedicated ZFS dataset.
  };
}