-- Lists every enabled mesh with its size and distance, and adds helpers to hide or simplify groups.
for _, f in ipairs(sdk.find_type_definition("via.render.LodMode"):get_fields()) do if f:is_static() then print("LodMode", f:get_name(), tostring(f:get_data(nil))) end end
local cam
for _, o in ipairs(LAB.find("via.render.RenderOutput")) do local g = o:call("get_GameObject") if g:call("get_Name") == "MainCamera" then cam = g:call("get_Transform"):call("get_Position") end end
LAB.M = {}
for _, x in ipairs(LAB.find("via.render.Mesh")) do
  if x:call("get_Enabled") then
    local g = x:call("get_GameObject")
    local ok, c, e = pcall(function() local b = x:call("get_WorldAABB") return b:call("getCenter"), b:call("getExtent") end)
    if ok and c and e then
      local root = g:call("get_Transform")
      for i = 1, 12 do local p = root:call("get_Parent") if not p then break end root = p end
      LAB.M[#LAB.M + 1] = { m = x:add_ref(), name = g:call("get_Name"), root = root:call("get_GameObject"):call("get_Name"),
        size = 2 * math.max(e.x, e.y, e.z), dist = math.sqrt((c.x-cam.x)^2 + (c.y-cam.y)^2 + (c.z-cam.z)^2) }
    end
  end
end
print("meshes measured", #LAB.M)
local bins = {}
for _, r in ipairs(LAB.M) do
  local s = r.size < 0.5 and "a<0.5m" or r.size < 2 and "b<2m" or r.size < 6 and "c<6m" or r.size < 20 and "d<20m" or "e>20m"
  local d = r.dist < 15 and "near" or r.dist < 40 and "mid" or "far"
  bins[s .. " " .. d] = (bins[s .. " " .. d] or 0) + 1
end
local l = {} for k, v in pairs(bins) do l[#l + 1] = k .. "=" .. v end table.sort(l) print(table.concat(l, ", "))
LAB.pick = function(f) LAB.P = {} for _, r in ipairs(LAB.M) do if f(r) then LAB.P[#LAB.P + 1] = r.m end end print("n=" .. #LAB.P) end
LAB.set = function(p, v) for _, m in ipairs(LAB.P) do pcall(m.call, m, "set_" .. p, v) end end
json.dump_file("lab_meshes.json", (function() local o = {} for _, r in ipairs(LAB.M) do o[#o + 1] = { name = r.name, root = r.root, size = r.size, dist = r.dist } end return o end)())