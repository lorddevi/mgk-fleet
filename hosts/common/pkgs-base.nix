# /hosts/common/pkgs-base.nix
{
  pkgs,
  ...
}:
{
  # Install some essential packages system-wide.
  environment.systemPackages = with pkgs; [
    vim
    git
    btop
  ];
}
