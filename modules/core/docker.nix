{ self, inputs, ... }: {
  flake.nixosModules.docker = { config, pkgs, ... }: {
    virtualisation.docker.enable = true;

    users.users.phil.extraGroups = [ "docker" ];
  };
}
