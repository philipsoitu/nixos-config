{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    paseo.url = "github:getpaseo/paseo";
    paseo.inputs.nixpkgs.follows = "nixpkgs";

    wrappers.url = "github:Lassulus/wrappers";
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";
  };

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs) lib;

      importAll =
        path:
        lib.fileset.toList (
          inputs.nixpkgs.lib.fileset.fileFilter (
            file: file.hasExt "nix" && file.name != "flake.nix" && !lib.hasPrefix "_" file.name
          ) path
        );
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = importAll ./.;
    };

}
