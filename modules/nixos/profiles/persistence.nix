# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem by redirecting
# critical files and directories to /persist.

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

    # 3. Ensure the target directories for other persistent state exist.
    systemd.tmpfiles.rules = [
      "d /persist/etc/ssh 0755 root root -"
      "d /persist/etc/NetworkManager/system-connections 0700 root root -"
    ];

    # 4. Create bind mount for NetworkManager connections.
    fileSystems."/etc/NetworkManager/system-connections" = {
      device = "/persist/etc/NetworkManager/system-connections";
      fsType = "none";
      options = [ "bind" ];
    };

    # 5. Service to write the declarative NetworkManager profile into the persistent location.
    systemd.services.write-lan-profile = {
      description = "Write declarative LAN profile to persistent storage";
      # Run after the persistent directory is mounted and available.
      after = [ "local-fs.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      # This script writes the profile content, but only if it doesn't already exist.
      script = ''
        LAN_PROFILE_PATH="/persist/etc/NetworkManager/system-connections/LAN.nmconnection"
        if [ ! -f "$LAN_PROFILE_PATH" ]; then
          echo "${config.mgk.networking.internal.lanProfileContent}" > "$LAN_PROFILE_PATH"
          chmod 0600 "$LAN_PROFILE_PATH"
        fi
      '';
    };
  };
}