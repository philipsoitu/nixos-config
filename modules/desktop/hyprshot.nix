{ self, inputs, ... }:
{
  flake.nixosModules.hyprshot =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.hyprshot
      ];
    };

  perSystem =
    { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.hyprshot = pkgs.hyprshot;
    };
}
