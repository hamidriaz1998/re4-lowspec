-- Development only: runs Lua sent through reframework/data/lab_cmd.json. Not part of the mod.
local last, tick = 0, 0
re.on_frame(function()
  tick = tick + 1
  if tick % 10 ~= 0 then return end
  local cmd = json.load_file("lab_cmd.json")
  if type(cmd) ~= "table" or not cmd.seq or cmd.seq == last then return end
  last = cmd.seq
  local out = {}
  local env = setmetatable({ print = function(...)
    local t = { ... }
    for i = 1, select("#", ...) do t[i] = tostring(t[i]) end
    out[#out + 1] = table.concat(t, " ")
  end }, { __index = _G })
  local fn, err = load(cmd.code, "lab", "t", env)
  local ok = fn ~= nil
  if fn then ok, err = pcall(fn) end
  json.dump_file("lab_out.json", { seq = cmd.seq, ok = ok, err = err and tostring(err) or "", out = out })
end)
