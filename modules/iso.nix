{ config, lib, pkgs, target, self, ... }:
let
  install = pkgs.writeShellApplication {
    name = "lifeos-install";
    runtimeInputs = with pkgs; [ util-linux cryptsetup btrfs-progs dosfstools coreutils gnugrep gnused parted gptfdisk systemd ];
    text = builtins.readFile ../scripts/install.sh;
  };
  launcher = pkgs.makeDesktopItem {
    name = "lifeos-install";
    desktopName = "Install Life OS (custom)";
    exec = "konsole -p TerminalColumns=90 -p TerminalRows=34 -e sudo lifeos-install";
    icon = "system-software-install";
    categories = [ "System" ];
  };
in {
  # Plasma 6 live session without Calamares (based on nixpkgs'
  # installation-cd-graphical-calamares-plasma6.nix, minus the installer),
  # so the only installer on the ISO is lifeos-install.
  isoImage.edition = lib.mkDefault "plasma6";
  services.desktopManager.plasma6 = { enable = true; enableQt5Integration = false; };
  services.displayManager = {
    plasma-login-manager.enable = true;
    autoLogin = { enable = true; user = "nixos"; };
  };
  environment.plasma6.excludePackages = [ pkgs.kdePackages.plasma-workspace-wallpapers ];
  programs.kde-pim.enable = false;
  programs.partition-manager.enable = true;
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.graphics.enable = true;
  networking.networkmanager.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  isoImage.squashfsCompression = "xz -Xdict-size 100%";
  image.baseName = lib.mkForce "lifeos-probook-26.11-x86_64";
  isoImage.storeContents = [ target.config.system.build.toplevel ];
  environment.etc."lifeos/target-system".text = "${target.config.system.build.toplevel}\n";
  environment.etc."lifeos/source".source = self.outPath;
  environment.systemPackages = with pkgs; [ install launcher pciutils usbutils smartmontools nvme-cli cryptsetup btrfs-progs dosfstools gptfdisk ];
  systemd.tmpfiles.settings."10-lifeos-desktop" = {
    "/home/nixos/Desktop".d = { user = "nixos"; group = "users"; mode = "0755"; };
    "/home/nixos/Desktop/lifeos-install.desktop"."L+".argument = "${launcher}/share/applications/lifeos-install.desktop";
    "/home/nixos/Desktop/gparted.desktop"."L+".argument = "${pkgs.gparted}/share/applications/gparted.desktop";
  };
}
