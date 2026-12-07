{ config, lib, pkgs, target, self, ... }:
let
  install = pkgs.writeShellApplication {
    name = "lifeos-install";
    runtimeInputs = with pkgs; [ util-linux cryptsetup btrfs-progs dosfstools coreutils gnugrep ];
    text = builtins.readFile ../scripts/install.sh;
  };
  launcher = pkgs.makeDesktopItem {
    name = "lifeos-install";
    desktopName = "Install Life OS (custom)";
    exec = "konsole -e sudo lifeos-install";
    icon = "system-software-install";
    categories = [ "System" ];
  };
in {
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.graphics.enable = true;
  networking.networkmanager.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  image.baseName = lib.mkForce "lifeos-probook-26.11-x86_64";
  isoImage.storeContents = [ target.config.system.build.toplevel ];
  environment.etc."lifeos/target-system".text = "${target.config.system.build.toplevel}\n";
  environment.etc."lifeos/source".source = self.outPath;
  environment.systemPackages = with pkgs; [ install launcher pciutils usbutils smartmontools nvme-cli cryptsetup btrfs-progs dosfstools gptfdisk ];
  systemd.tmpfiles.rules = [ "L+ /home/nixos/Desktop/lifeos-install.desktop - - - - ${launcher}/share/applications/lifeos-install.desktop" ];
}
