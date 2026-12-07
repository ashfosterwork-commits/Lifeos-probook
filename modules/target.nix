{ pkgs, ... }:
{
  networking.hostName = "lifeos";
  system.stateVersion = "26.11";
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.initrd.luks.devices.lifeos.device = "/dev/disk/by-label/LIFEOS_LUKS";
  fileSystems."/" = {
    device = "/dev/mapper/lifeos";
    fsType = "btrfs";
    options = [ "compress=zstd:3" "noatime" ];
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/LIFEOS_EFI";
    fsType = "vfat";
    options = [ "umask=0077" ];
  };
  services.fstrim.enable = true;
  users.users.life = {
    isNormalUser = true;
    description = "Life OS user";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
    initialHashedPassword = "!";
  };
  users.mutableUsers = true;
  security.sudo.wheelNeedsPassword = true;
  users.users.root.hashedPassword = "!";
}
