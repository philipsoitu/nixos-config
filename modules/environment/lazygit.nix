{ self, inputs, ... }:
{
  flake.nixosModules.lazygit =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.lazygit
      ];
    };

  perSystem =
    { pkgs, self', ... }:
    let
      lazygitConfig = pkgs.writeText "lazygit-config.yml" ''
        git:
          diffRenderers:
            - name: delta side-by-side
              colorArg: always
              command: delta --side-by-side --paging=never
      '';

      lazygitWrapped = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgs.lazygit;

        flags = {
          "--base-config-file" = toString lazygitConfig;
        };

        runtimeInputs = [
          self'.packages.git
          pkgs.delta
        ];
      };
    in
    {
      packages.lazygit = pkgs.symlinkJoin {
        name = "lazygit";
        paths = [ lazygitWrapped ];

        postBuild = ''
          ln -s $out/bin/lazygit $out/bin/lg
        '';

        meta.mainProgram = "lazygit";
      };
    };
}
