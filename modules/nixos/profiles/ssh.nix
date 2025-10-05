# /modules/nixos/profiles/ssh.nix
#
# Configures the OpenSSH daemon with our desired settings.

{ ... }:

{
  # Ensure the directory for persistent host keys exists.
  systemd.tmpfiles.rules = [
    "d /persist/etc/ssh 0755 root root -"
  ];

  # Link the persistent host keys to their standard location for compatibility.
  mgk.persistence.links = [
    {
      destination = "/etc/ssh/ssh_host_ed25519_key";
      source      = "/persist/etc/ssh/ssh_host_ed25519_key";
    }
    {
      destination = "/etc/ssh/ssh_host_ed25519_key.pub";
      source      = "/persist/etc/ssh/ssh_host_ed25519_key.pub";
    }
    {
      destination = "/etc/ssh/ssh_host_rsa_key";
      source      = "/persist/etc/ssh/ssh_host_rsa_key";
    }
    {
      destination = "/etc/ssh/ssh_host_rsa_key.pub";
      source      = "/persist/etc/ssh/ssh_host_rsa_key.pub";
    }
  ];

  services.openssh = {
    enable = true;
    # Set custom SSH port.
    ports = [ 42042 ];

    # Persist SSH host keys in the /persist dataset.
    hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
      { path = "/persist/etc/ssh/ssh_host_rsa_key"; type = "rsa"; bits = 4096; }
    ];

    # Allow password authentication for root and normal users for our initial setup.
    # It is highly recommended to disable this and use key-based auth in the future.
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "yes"; # Use "yes" to allow password login for root.
    };
  };
}
