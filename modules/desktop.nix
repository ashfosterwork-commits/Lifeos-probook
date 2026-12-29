{ pkgs, ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  services.displayManager.defaultSession = "plasma";
  programs.hyprland.enable = true;
  programs.dux-shell = { enable = true; systemd.enable = false; };
  # Hyprland locks on idle and before sleep (Plasma does this by itself).
  # Started from hyprland.conf only, so it never runs inside Plasma.
  environment.systemPackages = [ pkgs.hyprlock pkgs.hypridle pkgs.kdePackages.plasma5support
   (pkgs.runCommand "still-progress" { } ''
    dest="$out/share/plasma/plasmoids/os.still.progress"
    mkdir -p "$dest"
    cp -r ${./progress}/. "$dest/"
  '') ];
  environment.pathsToLink = [ "/share/plasma" ];
  security.pam.services.hyprlock = { };
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  programs.dconf.enable = true;
  xdg.portal.enable = true;

  environment.etc."still/hypr/hyprland.conf".source = ./hyprland.conf;
  environment.etc."still/hypr/hypridle.conf".source = ./hypridle.conf;
  environment.etc."still/hypr/hyprlock.conf".source = ./hyprlock.conf;
  # Copy the starter configs on first login without overwriting your edits.
  systemd.user.services.still-hyprland-config = {
    description = "Seed STILL. OS Hyprland config";
    wantedBy = [ "default.target" ];
    serviceConfig = { Type = "oneshot"; };
    script = ''
      mkdir -p "$HOME/.config/hypr"
      for f in hyprland.conf hypridle.conf hyprlock.conf; do
        if [ ! -e "$HOME/.config/hypr/$f" ]; then
          cp "/etc/still/hypr/$f" "$HOME/.config/hypr/$f"
          chmod u+w "$HOME/.config/hypr/$f"
        fi
      done
    '';
  };
}
