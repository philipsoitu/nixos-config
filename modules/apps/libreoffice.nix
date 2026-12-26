{ self, inputs, ... }:
{
  flake.nixosModules.libreoffice =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.libreoffice-qt ];
    };

  perSystem =
    { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.libreoffice = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgs.libreoffice-qt;
      };
    };
}
