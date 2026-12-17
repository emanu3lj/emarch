-- Diagnostics at the end of the line, like the built-in `virtual_text`, except
-- that a message too long for the space left is not cut off at the window's
-- edge: it moves to the rows below its line, wrapped to the window's width.

local M = {}

local api = vim.api
local NS = api.nvim_create_namespace("diagnostic_wrap")
local HL = {
  "DiagnosticVirtualTextError",
  "DiagnosticVirtualTextWarn",
  "DiagnosticVirtualTextInfo",
  "DiagnosticVirtualTextHint",
}
local GAP = 4 -- spaces between the code and a message at the end of the line

local shown = {} -- shown[bufnr][diagnostic namespace] = diagnostics

local width_of = vim.fn.strdisplaywidth

-- Splits text into rows of at most `limit` cells, breaking between words.
local function wrap(text, limit)
  local rows, row = {}, ""
  for word in text:gmatch("%S+") do
    while width_of(word) > limit do -- a word wider than a whole row is cut
      if row ~= "" then
        table.insert(rows, row)
        row = ""
      end
      table.insert(rows, vim.fn.strcharpart(word, 0, limit))
      word = vim.fn.strcharpart(word, limit)
    end
    if row == "" then
      row = word
    elseif width_of(row) + 1 + width_of(word) <= limit then
      row = row .. " " .. word
    else
      table.insert(rows, row)
      row = word
    end
  end
  if row ~= "" then
    table.insert(rows, row)
  end
  return rows
end

-- Cells already taken on the row where the line ends: its text (inlay hints
-- included) plus end-of-line text from others, like the debugger's values.
local function used_cells(bufnr, win, lnum, width, leftcol)
  local eol = vim.fn.virtcol({ lnum + 1, "$" }, false, win) - 1
  local used
  if vim.wo[win].wrap then
    used = (eol > 0 and eol % width == 0) and width or eol % width
  else
    used = math.max(0, eol - leftcol)
  end
  local marks = api.nvim_buf_get_extmarks(bufnr, -1, { lnum, 0 }, { lnum, -1 }, { details = true, type = "virt_text" })
  for _, mark in ipairs(marks) do
    local details = mark[4]
    if details.ns_id ~= NS and (details.virt_text_pos or "eol") == "eol" then
      for _, chunk in ipairs(details.virt_text) do
        used = used + width_of(chunk[1])
      end
    end
  end
  return used
end

-- The message up to its detail lines: ty adds "info: Searched in the following
-- paths ...", ruff "help: Remove unused import". <C-w>d shows all of it.
local function headline(message)
  local kept = {}
  for line in message:gmatch("[^\n]+") do
    local detail = line:match("^%s*info:") or line:match("^%s*note:") or line:match("^%s*help:")
    if detail and #kept > 0 then
      break
    end
    table.insert(kept, line)
  end
  return vim.trim((table.concat(kept, " "):gsub("%s+", " ")))
end

local function render(bufnr)
  if not api.nvim_buf_is_loaded(bufnr) then
    return
  end
  api.nvim_buf_clear_namespace(bufnr, NS, 0, -1)

  local win = api.nvim_get_current_win()
  if api.nvim_win_get_buf(win) ~= bufnr then
    win = vim.fn.bufwinid(bufnr)
  end
  if win == -1 then
    return -- drawn when the buffer is put in a window
  end

  local last = api.nvim_buf_line_count(bufnr) - 1
  local by_line = {}
  for _, diagnostics in pairs(shown[bufnr] or {}) do
    for _, d in ipairs(diagnostics) do
      local lnum = math.min(d.lnum, last)
      by_line[lnum] = by_line[lnum] or {}
      table.insert(by_line[lnum], d)
    end
  end

  local info = vim.fn.getwininfo(win)[1]
  local width = info.width - info.textoff
  local leftcol = info.leftcol or 0
  if width < 20 then
    return
  end

  for lnum, diagnostics in pairs(by_line) do
    -- One square per diagnostic, then the message of the most severe one
    table.sort(diagnostics, function(a, b)
      return a.severity > b.severity
    end)
    local top = diagnostics[#diagnostics]
    local squares = {}
    for _, d in ipairs(diagnostics) do
      table.insert(squares, { "■", HL[d.severity] })
    end
    local message = headline(top.message)
    local hl = HL[top.severity]

    if used_cells(bufnr, win, lnum, width, leftcol) + GAP + #squares + 1 + width_of(message) <= width then
      local chunks = { { (" "):rep(GAP) } }
      vim.list_extend(chunks, squares)
      table.insert(chunks, { " " .. message, hl })
      api.nvim_buf_set_extmark(bufnr, NS, lnum, 0, { virt_text = chunks, virt_text_pos = "eol", hl_mode = "combine" })
    else
      -- Under the line, starting at its indentation; later rows line up with the text
      local indent = api.nvim_win_call(win, function()
        return vim.fn.indent(lnum + 1)
      end)
      indent = math.max(0, math.min(indent, width - 40))
      local hang = #squares + 1
      local virt_lines = {}
      for i, row in ipairs(wrap(message, width - indent - hang)) do
        if i == 1 then
          local chunks = { { (" "):rep(indent) } }
          vim.list_extend(chunks, squares)
          table.insert(chunks, { " " .. row, hl })
          table.insert(virt_lines, chunks)
        else
          table.insert(virt_lines, { { (" "):rep(indent + hang) }, { row, hl } })
        end
      end
      api.nvim_buf_set_extmark(bufnr, NS, lnum, 0, { virt_lines = virt_lines, hl_mode = "combine" })
    end
  end
end

function M.setup()
  vim.diagnostic.handlers.wrapped_text = {
    show = function(namespace, bufnr, diagnostics)
      shown[bufnr] = shown[bufnr] or {}
      shown[bufnr][namespace] = diagnostics
      render(bufnr)
    end,
    hide = function(namespace, bufnr)
      if shown[bufnr] then
        shown[bufnr][namespace] = nil
        render(bufnr)
      end
    end,
  }
  vim.diagnostic.config({ virtual_text = false, wrapped_text = true })

  local group = api.nvim_create_augroup("diagnostic_wrap", { clear = true })
  local function render_win(win)
    if api.nvim_win_is_valid(win) and shown[api.nvim_win_get_buf(win)] then
      render(api.nvim_win_get_buf(win))
    end
  end
  -- What fits depends on the window's width and on what else is on the line
  -- (inlay hints and the debugger's values arrive after the diagnostics).
  api.nvim_create_autocmd({ "BufWinEnter", "CursorHold" }, {
    group = group,
    callback = function()
      render_win(api.nvim_get_current_win())
    end,
  })
  api.nvim_create_autocmd("WinResized", {
    group = group,
    callback = function()
      for _, win in ipairs(vim.v.event.windows) do
        render_win(win)
      end
    end,
  })
  api.nvim_create_autocmd("WinScrolled", { -- sideways scrolling, with 'nowrap'
    group = group,
    callback = function()
      for win, change in pairs(vim.v.event) do
        if win ~= "all" and change.leftcol ~= 0 then
          render_win(tonumber(win))
        end
      end
    end,
  })
  api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(args)
      shown[args.buf] = nil
    end,
  })
end

return M
