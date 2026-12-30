{ lib, ... }:
{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.graphics.enable = true;
  # Leave CPU frequency driver selection to the kernel on Picasso.
  boot.kernelModules = [ "thinkpad_acpi" ];
  services.libinput.enable = true;

  # Use the same layout for live installation, early unlock and login.
  i18n.defaultLocale = lib.mkForce "en_GB.UTF-8";
  i18n.extraLocales = lib.mkForce [ ];
  i18n.supportedLocales = lib.mkForce [ "C.UTF-8/UTF-8" "en_GB.UTF-8/UTF-8" ];
  services.xserver.xkb.layout = lib.mkForce "gb";
  console.keyMap = lib.mkForce "uk";
  console.earlySetup = true;
  programs.firefox = {
    enable = true;
    languagePacks = [ "en-GB" ];
    policies.RequestedLocales = [ "en-GB" ];
  };
}
