vim.api.nvim_create_user_command("OpenDiff", function() require("opendiff").open() end, {})
