{ self, inputs, ... }:
{
  flake.nixosModules.desktop =
    { ... }:
    {
      imports = [
        self.nixosModules.dunst
        self.nixosModules.hyprcursor
        self.nixosModules.hyprland
        self.nixosModules.hyprpaper
        self.nixosModules.hyprshot
        self.nixosModules.waybar
        self.nixosModules.wofi
        self.nixosModules.sddm
      ];
    };

  perSystem =
    { lib, pkgs, self', ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.desktop = self'.packages.hyprland;
    };
}
