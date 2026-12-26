{ self, inputs, ... }:
{
  flake.nixosModules.chromium =
    { pkgs, ... }:
    {
      programs.chromium.enable = true;

      environment.systemPackages = [ pkgs.chromium ];
    };

  perSystem =
    { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.chromium = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgs.chromium;
      };
    };
}
