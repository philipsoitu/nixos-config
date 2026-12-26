{ self, inputs, ... }:
{
  flake.nixosModules.dunst =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.dunst
      ];
    };

  perSystem =
    { lib, pkgs, ... }:
    let
      dunstConfig = pkgs.writeText "dunstrc" ''
        [global]
        frame_color = "#d5c4a1"
        separator_color = "#d5c4a1"

        [base16_low]
        msg_urgency = low
        background = "#3c3836"
        foreground = "#665c54"

        [base16_normal]
        msg_urgency = normal
        background = "#504945"
        foreground = "#d5c4a1"

        [base16_critical]
        msg_urgency = critical
        background = "#fb4934"
        foreground = "#ebdbb2"
      '';
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      packages.dunst = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgs.dunst;

        flags = {
          "-conf" = "${dunstConfig}";
        };
      };
    };
}
