{ ... }:
{
  flake.nvimPlugins.diffview = { pkgs, ... }: {
    plugins = with pkgs.vimPlugins; [
      diffview-nvim
    ];

    lua = builtins.readFile ./diffview.lua;
  };
}
