local diffview = require("diffview")

diffview.setup({})

vim.keymap.set("n", "<leader>dv", "<cmd>DiffviewOpen<cr>", { desc = "Open diff view" })
vim.keymap.set("n", "<leader>dx", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" })
vim.keymap.set("n", "<leader>dh", "<cmd>DiffviewFileHistory<cr>", { desc = "File history" })
