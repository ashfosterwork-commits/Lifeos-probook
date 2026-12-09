{ pkgs, ... }:
let
  btrfsOpts = [ "compress=zstd:3" "noatime" ];
in
{
  networking.hostName = "lifeos";
  system.stateVersion = "26.11";

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 15;
  boot.loader.efi.canTouchEfiVariables = true;
  # systemd in the initrd: unlocks LUKS and resumes from the hibernation
  # swapfile using the HibernateLocation EFI variable, so no resume_offset
  # has to be baked into this prebuilt system.
  boot.initrd.systemd.enable = true;
  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.initrd.luks.devices.lifeos = {
    device = "/dev/disk/by-label/LIFEOS_LUKS";
    allowDiscards = true;
  };

  # Btrfs subvolumes created by lifeos-install: @ @home @nix @swap,
  # plus @home/.snapshots for snapper.
  fileSystems."/" = { device = "/dev/mapper/lifeos"; fsType = "btrfs"; options = [ "subvol=@" ] ++ btrfsOpts; };
  fileSystems."/home" = { device = "/dev/mapper/lifeos"; fsType = "btrfs"; options = [ "subvol=@home" ] ++ btrfsOpts; };
  fileSystems."/nix" = { device = "/dev/mapper/lifeos"; fsType = "btrfs"; options = [ "subvol=@nix" ] ++ btrfsOpts; };
  fileSystems."/swap" = { device = "/dev/mapper/lifeos"; fsType = "btrfs"; options = [ "subvol=@swap" "noatime" ]; };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/LIFEOS_EFI";
    fsType = "vfat";
    options = [ "umask=0077" ];
  };

  # Swapfile sized to RAM by the installer; used for hibernation.
  # zram (common.nix) has higher priority for everyday swapping.
  swapDevices = [{ device = "/swap/swapfile"; priority = 0; }];

  # Lid closed: sleep, then hibernate after 90 minutes so a flat battery
  # never loses open work.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };
  systemd.sleep.settings.Sleep.HibernateDelaySec = "90min";

  # Hourly snapshots of /home, kept 12 hours / 7 days / 4 weeks.
  services.snapper.configs.home = {
    SUBVOLUME = "/home";
    ALLOW_USERS = [ "life" ];
    TIMELINE_CREATE = true;
    TIMELINE_CLEANUP = true;
    TIMELINE_LIMIT_HOURLY = 12;
    TIMELINE_LIMIT_DAILY = 7;
    TIMELINE_LIMIT_WEEKLY = 4;
    TIMELINE_LIMIT_MONTHLY = 0;
    TIMELINE_LIMIT_QUARTERLY = 0;
    TIMELINE_LIMIT_YEARLY = 0;
  };
  services.btrfs.autoScrub = { enable = true; interval = "monthly"; fileSystems = [ "/" ]; };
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
