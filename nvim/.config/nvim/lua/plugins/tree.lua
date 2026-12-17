-- File tree on the left, like VS Code's Explorer (nvim-tree).
--
--   <C-b>  Show / hide it (replaces Vim's page-up; <C-u> still scrolls up)
--
-- Click a folder to open or close it, click a file to open it. It follows the
-- file you're editing and marks git changes. Keys inside: a new file (end with
-- / for a folder), r rename, d delete, x/c/p cut/copy/paste, H dotfiles, g? all.

-- nvim-tree replaces netrw: `nvim .` opens the tree. Must be set before netrw loads
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.pack.add({ "https://github.com/nvim-tree/nvim-tree.lua" })

local api = require("nvim-tree.api")

require("nvim-tree").setup({
  view = { width = 32 },
  update_focused_file = { enable = true },
  on_attach = function(buf)
    api.config.mappings.default_on_attach(buf)
    -- One click opens, like VS Code (the default needs a double click). Skip the
    -- release that ends a drag of the window border, where line is 0
    vim.keymap.set("n", "<LeftRelease>", function()
      local pos = vim.fn.getmousepos()
      if pos.winid == vim.api.nvim_get_current_win() and pos.line > 0 then
        api.node.open.edit()
      end
    end, { buffer = buf, desc = "Open folder / file" })
  end,
})

vim.keymap.set("n", "<C-b>", function()
  api.tree.toggle({ find_file = true, focus = false })
end, { desc = "Show / hide the file tree" })

-- :q on the last file also closes the tree, instead of leaving it alone on screen
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local tree_win = api.tree.winid()
    if not tree_win or vim.api.nvim_get_current_win() == tree_win then
      return
    end
    local others = vim.tbl_filter(function(win)
      return win ~= tree_win and vim.api.nvim_win_get_config(win).relative == ""
    end, vim.api.nvim_tabpage_list_wins(0))
    if #others == 1 then
      vim.api.nvim_win_close(tree_win, true)
    end
  end,
})
