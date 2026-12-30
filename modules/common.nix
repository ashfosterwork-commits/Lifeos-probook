{ config, pkgs, lib, ... }:
let
  ppctl = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl";
in
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 21d"; };
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "vscode" "claude-code" ];

  imports = [ ./x395.nix ];
  hardware.bluetooth = { enable = true; powerOnBoot = false; };

  # Networking for travel: NetworkManager with captive-portal detection
  # (hotel/cafe login pages), USB tethering from a phone works out of the
  # box, Tailscale for a private network over public Wi-Fi.
  networking.networkmanager = {
    enable = true;
    wifi.macAddress = "random";
    settings.connectivity = {
      uri = "http://nmcheck.gnome.org/check_network_status.txt";
      interval = 300;
    };
  };
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
  services.tailscale = { enable = true; useRoutingFeatures = "client"; };

  # Time zone follows your location (Cambodia, Vietnam, Laos, Thailand ...).
  services.automatic-timezoned.enable = true;

  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  security.rtkit.enable = true;

  # Battery: power-saver when unplugged, balanced when charging.
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", RUN+="${ppctl} set power-saver"
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="1", RUN+="${ppctl} set balanced"
  '';
  services.fwupd.enable = true;

  services.printing.enable = false;
  services.openssh.enable = false;
  zramSwap = { enable = true; memoryPercent = 25; priority = 100; };

  # ~/still is where STILL. OS's own agent and dashboard services will live.
  systemd.user.tmpfiles.rules = [ "d %h/still 0755 - - -" "d %h/still/services 0755 - - -" ];

  environment.systemPackages = with pkgs; [
    git python3 nodejs vscode claude-code curl wget nano vim unzip p7zip
    btop lm_sensors pciutils usbutils smartmontools nvme-cli
    networkmanagerapplet brightnessctl wl-clipboard
    kitty fuzzel pavucontrol blueman grim slurp
    snapper btrfs-progs compsize
    kdePackages.dolphin kdePackages.konsole
  ];
}
