-- Lets the debugger's REPL (the "immediate window"), watches and hover accept
-- more C# than netcoredbg evaluates on its own:
--
--   input.Length, args.Length     no .Length on strings and arrays
--   input[0], grid[y][x]          no indexer on strings
--   Math.Max(1, 2), int.Parse(s)  it wants System.Math, System.Int32
--   key = "abc", i += 1, i++      no assignments (REPL only)
--
-- An expression is first sent as typed. Only when netcoredbg rejects it is it
-- rewritten into something it does understand (input.get_Length(), ...).
-- Still impossible: lambdas / LINQ, casts, ?:, $"..." and new.

local M = {}

local SYSTEM = {
  string = "String",
  char = "Char",
  bool = "Boolean",
  int = "Int32",
  long = "Int64",
  double = "Double",
  String = "String",
  Char = "Char",
  Math = "Math",
  Convert = "Convert",
  Console = "Console",
  DateTime = "DateTime",
  Environment = "Environment",
}

-- Swaps "strings" and 'c'hars for placeholders, so rewriting leaves them alone.
local function hide_literals(s)
  local lits, out, i = {}, {}, 1
  while i <= #s do
    local q = s:sub(i, i)
    if q == '"' or q == "'" then
      local j = i + 1
      while j <= #s and s:sub(j, j) ~= q do
        j = j + (s:sub(j, j) == "\\" and 2 or 1)
      end
      table.insert(lits, s:sub(i, j))
      table.insert(out, "\1" .. #lits .. "\2")
      i = j + 1
    else
      table.insert(out, q)
      i = i + 1
    end
  end
  return table.concat(out), lits
end

-- Calls done(rewritten). `lookup(text, cb)` evaluates text, to learn its type.
local function rewrite(expr, lookup, done)
  local hidden, lits = hide_literals(expr)
  local types = {}
  local step

  -- Only inside the coroutine below: waits for netcoredbg's answer.
  local function typeof(text)
    if types[text] == nil then
      lookup(
        text,
        vim.schedule_wrap(function(err, resp)
          step(not err and resp and resp.type and resp or false)
        end)
      )
      types[text] = coroutine.yield()
    end
    return types[text]
  end

  -- Walks each `name.member[index].Method(args)` chain from left to right.
  local function chains(str)
    local out, pos = {}, 1
    while true do
      local from, to = str:find("%f[%w_%.][%a_][%w_]*", pos)
      if not from then
        break
      end
      table.insert(out, str:sub(pos, from - 1))
      local cur = str:sub(from, to)
      if SYSTEM[cur] and str:sub(to + 1, to + 1) == "." then
        cur = "System." .. SYSTEM[cur]
      end
      local pure = true -- no method call so far, so asking for its type runs no code
      local p = to + 1
      while true do
        local member = str:match("^%.([%a_][%w_]*)", p)
        local brackets = str:match("^%b[]", p)
        local call = str:match("^%b()", p)
        if member == "Length" and str:sub(p + 7, p + 7) ~= "(" then
          local t = pure and typeof(cur)
          local count = t and t.type:match("%[%]$") and t.result:match("%[(%d+)%]") -- an array reads {int[5]}
          if count then
            cur = count
          elseif (t and t.type == "string") or not pure then
            cur = cur .. ".get_Length()"
          else
            cur = cur .. ".Length"
          end
          p = p + 7
        elseif member then
          cur = cur .. "." .. member
          p = p + 1 + #member
        elseif brackets then
          local inner = chains(brackets:sub(2, -2))
          local t = pure and typeof(cur)
          if t and t.type == "string" then
            cur = cur .. ".get_Chars(" .. inner .. ")"
          else
            cur = cur .. "[" .. inner .. "]"
          end
          p = p + #brackets
        elseif call then
          cur = cur .. "(" .. chains(call:sub(2, -2)) .. ")"
          pure = false
          p = p + #call
        else
          break
        end
      end
      table.insert(out, cur)
      pos = p
    end
    table.insert(out, str:sub(pos))
    return table.concat(out)
  end

  local co = coroutine.create(function()
    local s = chains(hidden)
    s = s:gsub("([%)\2])%.Length%f[^%w_]", "%1.get_Length()") -- "abc".Length, (a + b).Length
    return (s:gsub("\1(%d+)\2", function(n)
      return lits[tonumber(n)]
    end))
  end)

  step = function(answer)
    local ok, result = coroutine.resume(co, answer)
    if not ok then
      done(expr) -- could not rewrite it: keep what was typed
    elseif coroutine.status(co) == "dead" then
      done(result)
    end
  end
  step()
end

-- `key = "abc"`, `i += 2`, `i++`  ->  what to set, and the value to give it
local function assignment(expr)
  local lhs, op, rhs = expr:match("^%s*([%a_][%w_%.]*)%s*([%+%-%*/%%]?)=%s*([^=>].*)$")
  if lhs then
    return lhs, op == "" and rhs or ("%s %s (%s)"):format(lhs, op, rhs)
  end
  lhs, op = expr:match("^%s*([%a_][%w_%.]*)%s*([%+%-])%2%s*$")
  if lhs then
    return lhs, ("%s %s 1"):format(lhs, op)
  end
end

local function explain(err)
  if type(err) ~= "table" or type(err.message) ~= "string" then
    return err
  end
  local kind = err.message:match("SyntaxKindNotImplementedException: (%w+) not implemented")
  if kind then
    err.message = ('netcoredbg can\'t evaluate this (%s). No lambdas / LINQ, casts, ?:, $"..." or new.'):format(kind)
  elseif err.message:match("0x80070057") then
    err.message = err.message
      .. " - netcoredbg could not run this. Often a generic or LINQ method"
      .. " (Distinct, string.Join, ...), which it can't call, or a value of the wrong type."
  end
  return err
end

-- Sends make(text); when that fails, once more with the text rewritten.
local function try(text, lookup, make, cb)
  make(text, function(err, resp)
    if not err then
      return cb(nil, resp)
    end
    rewrite(text, lookup, function(better)
      if better == text then
        return cb(explain(err), resp)
      end
      make(better, function(err2, resp2)
        cb(explain(err2), resp2)
      end)
    end)
  end)
end

-- Stands in for the session's "evaluate" request.
-- `request(command, args, cb)` sends to netcoredbg.
function M.evaluate(session, request, args, cb)
  local expr = args.expression:gsub("%s*;%s*$", "")

  local function evaluate(text, done)
    request("evaluate", vim.tbl_extend("force", args, { expression = text }), done)
  end

  local lhs, value
  if args.context == "repl" then
    lhs, value = assignment(expr)
  end
  if not lhs then
    return try(expr, evaluate, evaluate, cb)
  end

  try(value, evaluate, function(text, done)
    request("setExpression", { expression = lhs, value = text, frameId = args.frameId }, done)
  end, function(err)
    if err then
      return cb(err)
    end
    if session.current_frame then
      session:_request_scopes(session.current_frame) -- refresh variables panel and inline values
    end
    evaluate(lhs, cb)
  end)
end

return M
