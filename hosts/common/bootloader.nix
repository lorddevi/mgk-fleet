# /hosts/common/bootloader.nix
{
  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.useOSProber = false;
  boot.loader.efi.efiSysMountPoint = "/boot";
}
