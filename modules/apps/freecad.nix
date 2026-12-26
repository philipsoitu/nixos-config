{ self, inputs, ... }:
{
  flake.nixosModules.freecad =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.freecad ];
    };

  perSystem =
    { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.freecad = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgs.freecad;
      };
    };
}
