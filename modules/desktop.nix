{ pkgs, ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  services.displayManager.defaultSession = "plasma";
  programs.hyprland.enable = true;
  programs.dux-shell = { enable = true; systemd.enable = false; };
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  programs.dconf.enable = true;
  xdg.portal.enable = true;
  environment.etc."lifeos/hyprland.conf".source = ./hyprland.conf;
  systemd.user.services.lifeos-hyprland-config = {
    description = "Seed Life OS Hyprland config";
    wantedBy = [ "default.target" ];
    serviceConfig = { Type = "oneshot"; };
    script = ''
      mkdir -p "$HOME/.config/hypr"
      if [ ! -e "$HOME/.config/hypr/hyprland.conf" ]; then
        cp /etc/lifeos/hyprland.conf "$HOME/.config/hypr/hyprland.conf"
      fi
    '';
  };
}
