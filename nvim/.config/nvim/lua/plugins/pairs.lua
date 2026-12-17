-- Typing ( [ { or " adds the closing one; typing the closing one when it is
-- next just steps over it. <BS> in an empty pair deletes both, <CR> between
-- {} puts the block on its own lines.
vim.pack.add({ "https://github.com/nvim-mini/mini.pairs" })

-- Only when what follows is a space, the end of the line or punctuation. In
-- front of a word a bracket stays alone, so typing ( before `a + b` doesn't
-- give `()a + b`.
local free = "^[^\\][%s;:%.,=%}%]%)>]"

require("mini.pairs").setup({
  mappings = {
    ["("] = { action = "open", pair = "()", neigh_pattern = free },
    ["["] = { action = "open", pair = "[]", neigh_pattern = free },
    ["{"] = { action = "open", pair = "{}", neigh_pattern = free },
    -- not right after a letter either: r"raw", b"bytes"
    ['"'] = { action = "closeopen", pair = '""', neigh_pattern = "^[^\\%w][^%w]", register = { cr = false } },
  },
})

-- Rust: ' starts a lifetime (&'a str) as often as a char ('x'). No partner.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  callback = function(ev)
    vim.keymap.set("i", "'", "'", { buffer = ev.buf, desc = "Rust: ' without a closing one (lifetimes)" })
  end,
})
