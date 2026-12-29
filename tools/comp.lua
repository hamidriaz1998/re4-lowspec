-- What the merged scenery objects contain, and helpers to switch them by distance or by content.
local cam
for _, o in ipairs(LAB.find("via.render.RenderOutput")) do local g = o:call("get_GameObject") if g:call("get_Name") == "MainCamera" then cam = g:call("get_Transform"):call("get_Position") end end
LAB.C = {}
local gt = sdk.find_type_definition("via.render.CompositeMesh"):get_method("getInstanceGroup"):get_return_type()
local names = {} for _, m in ipairs(gt:get_methods()) do names[#names + 1] = m:get_name() end
print("group type", gt:get_full_name(), table.concat(names, " "))
local seen = {}
for _, x in ipairs(LAB.find("via.render.CompositeMesh")) do
  local b = x:call("get_WorldAABB") local c, e = b:call("getCenter"), b:call("getExtent")
  local r = { x = x:add_ref(), size = 2 * math.max(e.x, e.y, e.z), groups = x:call("getInstanceGroupCount"), paths = {} }
  local dx, dy, dz = math.max(0, math.abs(c.x-cam.x)-e.x), math.max(0, math.abs(c.y-cam.y)-e.y), math.max(0, math.abs(c.z-cam.z)-e.z)
  r.dist = math.sqrt(dx*dx + dy*dy + dz*dz)
  for i = 0, math.min(r.groups, 200) - 1 do
    local ok, p = pcall(function() local g = x:call("getInstanceGroup", i) return g:call("get_Mesh"):call("get_ResourcePath") end)
    if ok and p then r.paths[#r.paths + 1] = p:match("[^/]+$") or p seen[r.paths[#r.paths]] = (seen[r.paths[#r.paths]] or 0) + 1 else r.err = tostring(p) end
  end
  LAB.C[#LAB.C + 1] = r
end
for i, r in ipairs(LAB.C) do print(i, string.format("size %.0f dist %.0f groups %d %s", r.size, r.dist, r.groups, table.concat(r.paths, ",", 1, math.min(3, #r.paths))), i == 1 and r.err or "") end
LAB.cset = function(f, v) for _, r in ipairs(LAB.C) do if f(r) then pcall(r.x.call, r.x, "set_Enabled", v) end end end