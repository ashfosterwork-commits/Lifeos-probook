{
  description = "Life OS base — HP ProBook 635 Aero G8";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/3fa8acbc070dd90e4fca0ddf94ed5d7a891c889b";
  outputs = { self, nixpkgs }: let
    system = "x86_64-linux";
    target = nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [ ./modules/common.nix ./modules/desktop.nix ./modules/target.nix ];
    };
    installer = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit target self; };
      modules = [
        "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix"
        ./modules/iso.nix
      ];
    };
  in {
    nixosConfigurations = { probook = target; live = installer; };
    packages.${system} = {
      default = installer.config.system.build.isoImage;
      iso = installer.config.system.build.isoImage;
      target = target.config.system.build.toplevel;
    };
  };
}
