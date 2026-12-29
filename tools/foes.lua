LAB.foes = {}
local seen = {}
local cam
for _, o in ipairs(LAB.find("via.render.RenderOutput")) do local g = o:call("get_GameObject") if g:call("get_Name") == "MainCamera" then cam = g:call("get_Transform"):call("get_Position") end end
for _, x in ipairs(LAB.find("via.render.Mesh")) do
  local tr = x:call("get_GameObject"):call("get_Transform") local root = tr
  for i = 1, 12 do local p = root:call("get_Parent") if not p then break end root = p end
  local g = root:call("get_GameObject") local n = g:call("get_Name")
  if n:match("^ch1c0z1_body") then
    local a = root:get_address()
    if not seen[a] then local p = root:call("get_Position") seen[a] = { 0, 0, math.sqrt((p.x-cam.x)^2 + (p.y-cam.y)^2 + (p.z-cam.z)^2) } end
    seen[a][1] = seen[a][1] + 1
    if x:call("get_Enabled") then seen[a][2] = seen[a][2] + 1 LAB.foes[#LAB.foes + 1] = x:add_ref() end
  end
end
local l = {} for _, s in pairs(seen) do l[#l + 1] = string.format("%.0fm:%d/%d", s[3], s[2], s[1]) end
print("enemies", #l, "enabled meshes", #LAB.foes, table.concat(l, " "))
LAB.foe = function(on) for _, x in ipairs(LAB.foes) do pcall(x.call, x, "set_Enabled", on) end print("set", #LAB.foes, on) end
LAB.foelod = function(mode, lvl) for _, x in ipairs(LAB.foes) do pcall(x.call, x, "set_LodMode", mode) if lvl then pcall(x.call, x, "set_LodLevel", lvl) end end end
LAB.foesh = function(on) for _, x in ipairs(LAB.foes) do pcall(x.call, x, "set_DrawShadowCast", on) end end