{ self, ... }: {
  flake.nixosModules.pi =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.pi
      ];
    };

  perSystem =
    { pkgs, ... }:
    let
      models = ./models.json;
      selectedTheme = self.theme.pi;
      selectedThemeName = (builtins.fromJSON (builtins.readFile selectedTheme)).name;
    in
    {
      packages.pi = pkgs.writeShellApplication {
        name = "pi";

        runtimeInputs = [ pkgs.pi-coding-agent ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.wl-clipboard
        ];

        text = ''
          mkdir -p "$HOME/.pi/agent/themes"

          cp -f ${models} "$HOME/.pi/agent/models.json"
          cp -f ${selectedTheme} "$HOME/.pi/agent/themes/${selectedThemeName}.json"

          exec ${pkgs.pi-coding-agent}/bin/pi --use-theme ${selectedThemeName} "$@"
        '';
      };
    };
}
