{ self, inputs, ... }:
{
  flake.nixosModules.tmux-sessionizer =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.tmux-sessionizer
      ];
    };

  perSystem =
    { pkgs, ... }:
    {
      packages.tmux-sessionizer = pkgs.writeShellApplication {
        name = "tmux-sessionizer";

        runtimeInputs = with pkgs; [
          fzf
          nix
          gnugrep
          self.packages.${pkgs.stdenv.hostPlatform.system}.tmux
          findutils
          coreutils
        ];

        text = ''
          export TMUX_SESSIONIZER_DEFAULT_SHELL="${pkgs.bashInteractive}/bin/bash"
          ${builtins.readFile ./tmux-sessionizer.sh}
        '';
      };
    };
}
