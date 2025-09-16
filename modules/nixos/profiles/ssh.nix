# /modules/nixos/profiles/ssh.nix
#
# Configures the OpenSSH daemon with our desired settings.

{ ... }:

{
  services.openssh = {
    enable = true;
    # Set custom SSH port.
    ports = [ 42042 ];
    # Allow password authentication for root and normal users for our initial setup.
    # It is highly recommended to disable this and use key-based auth in the future.
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "yes"; # Use "yes" to allow password login for root.
    };
  };
}
