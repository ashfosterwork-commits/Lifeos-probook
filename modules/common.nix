{ config, pkgs, lib, ... }:
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "vscode" ];
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.graphics.enable = true;
  hardware.bluetooth = { enable = true; powerOnBoot = false; };
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  security.rtkit.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.fwupd.enable = true;
  services.printing.enable = false;
  services.openssh.enable = false;
  boot.kernelParams = [ "amd_pstate=active" ];
  zramSwap = { enable = true; memoryPercent = 25; };
  time.timeZone = "Asia/Ho_Chi_Minh";
  i18n.defaultLocale = "en_GB.UTF-8";
  services.xserver.xkb.layout = "gb";
  console.keyMap = "uk";
  environment.systemPackages = with pkgs; [
    firefox git python3 nodejs vscode curl wget nano vim unzip p7zip
    btop lm_sensors pciutils usbutils smartmontools nvme-cli
    networkmanagerapplet brightnessctl wl-clipboard fastfetch
    kitty fuzzel pavucontrol blueman grim slurp
    kdePackages.dolphin kdePackages.konsole
  ];
}
