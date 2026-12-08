vim.api.nvim_create_user_command("OpenDiff", function() require("opendiff").open() end, {})

vim.keymap.set("n", "<leader>gd", "<cmd>OpenDiff<cr>", { desc = "[G]it [d]iff review" })
