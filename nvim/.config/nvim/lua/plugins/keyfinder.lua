local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local sorters = require("telescope.sorters")
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local entry_display = require("telescope.pickers.entry_display")

local config_dir = vim.fn.resolve(vim.fn.stdpath("config")) .. "/"
local index_modes = { ["1."] = "i", ["2."] = "n", ["2.1"] = "o", ["2.6"] = "o", ["3."] = "v" }
local vim_keys

local function pretty(key)
  key = key:gsub("CTRL%-SHIFT%-(%S)", "<C-S-%1>")
  key = key:gsub("CTRL%-<(%w+)>", "<C-%1>")
  key = key:gsub("CTRL%-(%S)", "<C-%1>")
  key = key:gsub(" ", ""):gsub("<C%-(%a)>", function(c)
    return "<C-" .. c:lower() .. ">"
  end)
  return key
end

local function pretty_lhs(lhs)
  local leader = vim.g.mapleader or "\\"
  if vim.startswith(lhs, leader) then
    return "<leader>" .. pretty(lhs:sub(#leader + 1))
  end
  return pretty(lhs)
end

local function read_vim_keys()
  local items, mode, last = {}, nil, nil
  for line in io.lines(vim.env.VIMRUNTIME .. "/doc/index.txt") do
    local section = line:match("^(%d%.%d?)%s.*%*%S+%*%s*$")
    if section then
      mode = index_modes[section] or (section:match("^2%.%d") and "n")
      if not mode then
        break
      end
    elseif mode then
      local tag, rest = line:match("^|([^|]+)|%s+(.+)$")
      if tag then
        local key, desc = rest:match("^(.-)\t+%s*(.*)$")
        last = { mode = mode, help = tag, raw = key or rest, key = pretty(key or rest) }
        last.desc = (desc or ""):gsub("^[%d,]+%s%s+", "")
        table.insert(items, last)
      elseif last and line:match("^%s+%S") and not line:match("%S\t") then
        last.desc = vim.trim(last.desc .. " " .. vim.trim(line))
      else
        last = nil
      end
    end
  end
  return items
end

local function collect()
  local mine, other = {}, {}
  for _, mode in ipairs({ "n", "i", "x", "o" }) do
    for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
      if not m.lhs:find("<Plug>") then
        local script = m.sid > 0 and vim.fn.getscriptinfo({ sid = m.sid })[1]
        local is_mine = script and vim.startswith(script.name, config_dir) or false
        local item = {
          mine = is_mine,
          mode = mode == "x" and "v" or mode,
          raw = m.lhs,
          key = pretty_lhs(m.lhs),
          desc = m.desc or m.rhs or "",
        }
        table.insert(is_mine and mine or other, item)
      end
    end
  end
  table.sort(mine, function(a, b)
    return a.key < b.key
  end)
  vim_keys = vim_keys or read_vim_keys()
  return vim.list_extend(vim.list_extend(mine, other), vim_keys)
end

local displayer = entry_display.create({
  separator = " ",
  items = { { width = 4 }, { width = 1 }, { width = 18 }, { remaining = true } },
})

local function make_entry(item)
  return {
    value = item,
    ordinal = table.concat({ item.key, item.raw, item.desc }, " "),
    display = function()
      return displayer({
        { item.mine and "mine" or "vim", item.mine and "Special" or "Comment" },
        { item.mode, "Comment" },
        { item.key, "Identifier" },
        item.desc,
      })
    end,
  }
end

local fzy = sorters.get_fzy_sorter()
local sorter = sorters.Sorter:new({
  discard = true,
  scoring_function = function(_, prompt, line, entry)
    local score = fzy:scoring_function(prompt, line)
    if score < 0 or entry.value.mine then
      return score
    end
    return score + 1
  end,
  highlighter = fzy.highlighter,
})

local function run(item)
  if item.help then
    vim.cmd.help(item.help)
  elseif item.mode == "n" then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(item.raw, true, false, true), "t", true)
  end
end

local function find_keys()
  pickers
    .new({ sorting_strategy = "ascending", layout_config = { prompt_position = "top" } }, {
      prompt_title = "Keys",
      finder = finders.new_table({ results = collect(), entry_maker = make_entry }),
      sorter = sorter,
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then
            run(entry.value)
          end
        end)
        return true
      end,
    })
    :find()
end

vim.keymap.set("n", "<leader>fk", find_keys, { desc = "Find keys" })
