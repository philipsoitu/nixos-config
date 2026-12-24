{ ... }: {
  flake.nvimPlugins.lspconfig = { pkgs, ... }: {

    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig
      conform-nvim
    ];

    runtimePkgs = with pkgs; [
      lua-language-server
      nil
      tinymist
      basedpyright
      ruff
      zls
      clang-tools
      arduino-language-server
      arduino-cli
      svelte-language-server
      vtsls
      gopls
      stylua
      nixfmt
      prettier
      gofumpt
      rust-analyzer
      rustfmt
    ];

    lua = builtins.readFile ./lspconfig.lua;
  };
}
