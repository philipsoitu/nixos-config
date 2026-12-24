local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    nix = { "nixfmt" },
    python = { "ruff_format" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    svelte = { "prettier" },
    json = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    go = { "gofumpt" },
    rust = { "rustfmt" },
    c = { "clang_format" },
    cpp = { "clang_format" },
  },
})

vim.keymap.set("n", "<C-f>", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

vim.lsp.enable({
  "lua_ls",
  "nil_ls",
  "tinymist",
  "basedpyright",
  "ruff",
  "zls",
  "clangd",
  "arduino_language_server",
  "svelte",
  "vtsls",
  "gopls",
  "rust_analyzer",
})

vim.lsp.config("arduino_language_server", {
  cmd = {
    "arduino-language-server",
    "-clangd",
    -- Use the board toolchain's headers, not the host headers added by Nix's wrapper.
    vim.fn.exepath("clangd-unwrapped"),
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
      }
    }
  }
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  end,
})
