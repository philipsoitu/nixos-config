{ self, inputs, ... }:
{
  flake.nixosModules.paseo =
    { pkgs, ... }:
    {
      imports = [
        self.nixosModules.paseo-desktop
        # Official NixOS module from upstream. nixpkgs only ships the packages,
        # not the module, so the input is wired up in flake.nix.
        inputs.paseo.nixosModules.paseo
      ];

      services.paseo = {
        enable = true;
        user = "phil";
        group = "users";
        # Use the same nixpkgs package as the rest of the system instead of the
        # upstream flake's own copy.
        package = pkgs.paseo;
      };
    };
}
