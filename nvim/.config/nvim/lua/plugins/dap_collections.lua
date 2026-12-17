-- Rider-style view of .NET collections in the debugger.
--
-- netcoredbg ignores [DebuggerTypeProxy], so a Dictionary shows up as its
-- internals (_buckets, _entries, _count, ...). This wraps the C# debug
-- session's requests and rebuilds a readable view instead:
--
--   d = {Dictionary<char, int>} Count = 3
--     ['r'] = 1
--     ['g'] = 2
--     ['b'] = 3
--     Raw View          <- the original internals, if you ever need them
--
-- Handles Dictionary, List, HashSet, Queue, Stack and ValueTuples like (1, 2).
-- Collections bigger than CHUNK items are split into [0..999], [1000..1999], ...

local M = {}

local CHUNK = 1000
local REF_BASE = 1000000000 -- ids for our own nodes, far above netcoredbg's

local KINDS = { Dictionary = "dict", List = "list", HashSet = "set", Queue = "queue", Stack = "stack" }
local INDEXABLE_KEYS = {
  char = true, string = true, int = true, long = true, short = true,
  byte = true, uint = true, ulong = true, ushort = true, sbyte = true,
}

local function kind_of(t)
  local name = t and t:match("^System%.Collections%.Generic%.(%w+)<.*>$")
  return name and KINDS[name]
end

local function short_type(t)
  t = t:gsub("System%.Collections%.Generic%.", ""):gsub("System%.", "")
  return (t:gsub("ValueTuple(%b<>)", function(args)
    return "(" .. args:sub(2, -2) .. ")"
  end))
end

local function by_name(vars)
  local t = {}
  for _, v in ipairs(vars or {}) do
    t[v.name:lower()] = v
  end
  return t
end

-- Runs `n` async jobs, calls done() once all have finished.
local function all(n, job, done)
  if n == 0 then
    return done()
  end
  local left = n
  for i = 1, n do
    job(i, function()
      left = left - 1
      if left == 0 then
        done()
      end
    end)
  end
end

local function wrap(session)
  local orig = session.request
  local st -- per-stop state, refs from netcoredbg are only valid until the next step
  local next_id = REF_BASE

  local function reset()
    st = { kinds = {}, evalnames = {}, synth = {}, setmap = {} }
  end
  reset()

  local function synth(node)
    next_id = next_id + 1
    st.synth[next_id] = node
    return next_id
  end

  local function fetch(ref, cb)
    orig(session, "variables", { variablesReference = ref }, function(err, resp)
      cb(err, resp and resp.variables or {})
    end)
  end

  -- Makes collections and tuples in `vars` look nice (edits them in place).
  local function decorate(vars, done)
    local todo = {}
    for _, v in ipairs(vars) do
      local ref = v.variablesReference or 0
      if ref > 0 and v.type then
        local kind = kind_of(v.type)
        if kind then
          st.kinds[ref] = kind
          st.evalnames[ref] = v.evaluateName
          table.insert(todo, v)
        elseif v.type:match("^System%.ValueTuple<") then
          table.insert(todo, v)
        end
      end
    end
    all(#todo, function(i, next_)
      local v = todo[i]
      fetch(v.variablesReference, function(err, children)
        if not err then
          local c = by_name(children)
          if kind_of(v.type) then
            local count = c.count or c._size or c._count
            v.value = ("{%s} Count = %s"):format(short_type(v.type), count and count.value or "?")
          else
            local parts = {}
            for n = 1, 7 do
              local item = c["item" .. n]
              if not item then
                break
              end
              parts[n] = item.value
            end
            if #parts > 0 then
              v.value = "(" .. table.concat(parts, ", ") .. ")"
            end
          end
        end
        next_()
      end)
    end, done)
  end

  local function raw(ref, cb)
    orig(session, "variables", { variablesReference = ref }, function(err, resp)
      if err or not resp then
        return cb(err, resp)
      end
      decorate(resp.variables or {}, function()
        cb(nil, resp)
      end)
    end)
  end

  local function key_label(key)
    return key.value:match("^%d+ ('.*')$") or key.value -- char: "114 'r'" -> "'r'"
  end

  -- Children of a collection: its items (or groups of items when it is big).
  -- `req_ref` is the id the UI asked for, `ref` the real collection behind it.
  local function expand(req_ref, ref, kind, first, last, cb)
    local top = first == nil
    local finished = false
    local function finish(items)
      if finished then
        return
      end
      finished = true
      if top then
        table.insert(items, { name = "Raw View", value = "", variablesReference = synth({ raw = ref }) })
      end
      cb(nil, { variables = items })
    end
    local function fail(e)
      if finished then
        return
      end
      finished = true
      vim.notify_once("dap collections: " .. tostring(e) .. " (showing raw view)", vim.log.levels.WARN)
      raw(ref, cb)
    end
    local function guard(fn)
      return function(...)
        local ok, e = pcall(fn, ...)
        if not ok then
          fail(e)
        end
      end
    end

    fetch(ref, guard(function(err, children)
      assert(not err, err)
      local c = by_name(children)
      local arr = (kind == "dict" or kind == "set") and c._entries or (kind == "list" and c._items) or c._array
      local used = (kind == "dict" or kind == "set") and c._count or c._size
      assert(arr and used, "unknown layout")
      local n = tonumber(used.value) or 0
      if arr.variablesReference == 0 or n == 0 then
        return finish({})
      end

      if top and n > CHUNK then
        local groups = {}
        for s = 0, n - 1, CHUNK do
          local e = math.min(s + CHUNK, n)
          table.insert(groups, {
            name = ("[%d..%d]"):format(s, e - 1),
            value = "",
            variablesReference = synth({ ref = ref, kind = kind, first = s, last = e }),
          })
        end
        return finish(groups)
      end
      first, last = first or 0, last or n

      fetch(arr.variablesReference, guard(function(err2, slots)
        assert(not err2, err2)
        local items = {}
        local setmap = {}
        st.setmap[req_ref] = setmap
        local parent = st.evalnames[ref]

        if kind == "list" or kind == "stack" or kind == "queue" then
          local head = kind == "queue" and tonumber(c._head.value) or 0
          for i = first, last - 1 do
            local slot
            if kind == "stack" then
              slot = n - 1 - i -- top of the stack first, like Rider
            else
              slot = (head + i) % #slots
            end
            local v = vim.deepcopy(slots[slot + 1])
            v.name = ("[%d]"):format(i)
            if kind == "list" and parent then
              v.evaluateName = ("%s[%d]"):format(parent, i)
            end
            setmap[v.name] = { ref = arr.variablesReference, name = slots[slot + 1].name }
            table.insert(items, v)
          end
          return decorate(items, guard(function()
            finish(items)
          end))
        end

        -- dict / set: read every used slot, skip the removed ones (next < -1)
        local entries = {}
        all(last - first, function(i, next_)
          local slot = slots[first + i]
          fetch(slot.variablesReference, function(err3, fields)
            entries[i] = not err3 and { slot = slot, f = by_name(fields) } or false
            next_()
          end)
        end, guard(function()
          local keys, vals, live = {}, {}, {}
          for i = 1, last - first do
            local e = entries[i]
            if e and e.f.next and tonumber(e.f.next.value) >= -1 then
              table.insert(live, e)
              table.insert(keys, e.f.key or e.f.value)
              table.insert(vals, e.f.value)
            end
          end
          local to_decorate = vim.list_extend(vim.list_extend({}, keys), kind == "dict" and vals or {})
          decorate(to_decorate, guard(function()
            for i, e in ipairs(live) do
              local v
              if kind == "dict" then
                local key, val = keys[i], vals[i]
                v = vim.deepcopy(val)
                v.name = "[" .. key_label(key) .. "]"
                v.evaluateName = parent and INDEXABLE_KEYS[key.type] and (parent .. "[" .. key_label(key) .. "]")
                  or val.evaluateName
                setmap[v.name] = { ref = e.slot.variablesReference, name = val.name }
              else
                v = vim.deepcopy(vals[i])
                v.name = ("[%d]"):format(first + i - 1)
              end
              table.insert(items, v)
            end
            finish(items)
          end))
        end))
      end))
    end))
  end

  local function handle(command, args, cb)
    if command == "variables" then
      local ref = args.variablesReference
      local node = st.synth[ref]
      if node and node.raw then
        return raw(node.raw, cb)
      elseif node then
        return expand(ref, node.ref, node.kind, node.first, node.last, cb)
      elseif st.kinds[ref] then
        return expand(ref, ref, st.kinds[ref], nil, nil, cb)
      end
      return raw(ref, cb)
    elseif command == "evaluate" then
      -- dap_eval first makes netcoredbg accept the expression (.Length, x = 1, ...)
      local function request(cmd, a, done)
        orig(session, cmd, a, done)
      end
      return require("plugins.dap_eval").evaluate(session, request, args, function(err, resp)
        if err or not resp or (resp.variablesReference or 0) == 0 then
          return cb(err, resp)
        end
        local v = {
          value = resp.result,
          type = resp.type,
          variablesReference = resp.variablesReference,
          evaluateName = args.expression,
        }
        decorate({ v }, function()
          resp.result = v.value
          cb(nil, resp)
        end)
      end)
    elseif command == "setVariable" then
      -- editing an item of our view = editing the real field behind it
      local target = (st.setmap[args.variablesReference] or {})[args.name]
      if target then
        args = vim.tbl_extend("force", args, { variablesReference = target.ref, name = target.name })
      end
      return orig(session, command, args, cb)
    end
  end

  -- Same calling convention as nvim-dap's Session:request (callback or coroutine).
  session.request = function(self, command, args, on_result)
    if command ~= "variables" and command ~= "evaluate" and command ~= "setVariable" then
      return orig(self, command, args, on_result)
    end
    if on_result then
      return handle(command, args, on_result)
    end
    local co, is_main = coroutine.running()
    if not co or is_main then
      return handle(command, args, function() end)
    end
    local sync, result = true, nil
    handle(command, args, function(err, resp)
      if sync then
        result = { err, resp }
      elseif coroutine.status(co) == "suspended" then
        coroutine.resume(co, err, resp)
      end
    end)
    sync = false
    if result then
      return result[1], result[2]
    end
    return coroutine.yield()
  end

  session.__collections_reset = reset
end

function M.setup()
  local dap = require("dap")
  dap.listeners.on_session["cs-collections"] = function(_, new)
    if new and new.config and new.config.type == "coreclr" and not new.__collections_reset then
      wrap(new)
    end
  end
  dap.listeners.before.event_stopped["cs-collections"] = function(session)
    if session.__collections_reset then
      session.__collections_reset()
    end
  end
end

return M
