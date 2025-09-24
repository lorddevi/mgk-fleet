# /modules/nixos/profiles/persistence.nix
#
# Manages persistent state for an ephemeral root filesystem.

{ config, lib, pkgs, ... }:

let
  # This script imperatively handles the persistence of /etc/machine-id,
  # emulating the logic from the 'impermanence' module to avoid NixOS
  # module system conflicts.
  persistMachineIdScript = pkgs.writeShellScript "persist-machine-id" ''
    set -e
    PERSIST_FILE="/persist/etc/machine-id"
    EPHEMERAL_FILE="/etc/machine-id"

    # Ensure parent directory in /persist exists
    mkdir -p "$(dirname "$PERSIST_FILE")"

    # If the persistent file doesn't exist or is empty, initialize it.
    # This will trigger systemd-machine-id-setup on the first boot.
    if [ ! -s "$PERSIST_FILE" ]; then
      echo "uninitialized" > "$PERSIST_FILE"
      chmod 0444 "$PERSIST_FILE"
    fi

    # Mount the persistent file over the ephemeral location.
    # The 'touch' ensures the mount point exists as a file before mounting.
    touch "$EPHEMERAL_FILE"
    mount -o bind "$PERSIST_FILE" "$EPHEMERAL_FILE"
  '';
in
{
  config = {
    # 1. Persist SSH host keys via direct configuration (using the /persist junk drawer)
    services.openssh.hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      { path = "/persist/etc/ssh/ssh_host_rsa_key"; type = "rsa"; bits = 4096; }
    ];

    # 2. Ensure directories for other persistent state exist.
    systemd.tmpfiles.rules = [
      "d /persist/etc/ssh 0755 root root -"
      "d /persist/etc/NetworkManager/system-connections 0700 root root -"
    ];

    # 3. Create a secondary bind mount to make the NM connections dataset also visible under /persist.
    fileSystems."/persist/etc/NetworkManager/system-connections" = {
      device = "/etc/NetworkManager/system-connections";
      fsType = "none";
      options = [ "bind" ];
    };

    # 4. A dedicated service to handle machine-id persistence.
    systemd.services.persist-machine-id = {
      description = "Persist /etc/machine-id by bind mounting from /persist";
      # This must run after /persist is mounted.
      wantedBy = [ "local-fs.target" ];
      after = [ "local-fs.target" ];
      # It must run before the id is actually needed and committed.
      before = [ "systemd-machine-id-commit.service" ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true; # This is crucial to keep the mount active
        ExecStart = "${persistMachineIdScript}";
      };
    };
  };
}
