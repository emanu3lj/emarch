vim.pack.add({ "https://github.com/FylerOrg/fyler.nvim" })

local fyler = require("fyler")
fyler.setup({
  use_as_default_explorer = false,
  integrations = { icon = "nvim_web_devicons" },
  ui = { indent_guides = true, hidden_items = { switches = {} } },
})

vim.keymap.set("n", "_", function()
  fyler.toggle({ kind = "split_left_most" })
end, { desc = "File tree" })
