-- Helpers for cloth and detail-level tests. Originals are kept so everything can be put back.
LAB.cloth = LAB.cloth or {}
if #LAB.cloth == 0 then for _, x in ipairs(LAB.find("via.dynamics.GpuCloth")) do LAB.cloth[#LAB.cloth + 1] = { x = x:add_ref(), prop = x:call("get_GameObject"):call("get_Name"):match("^GPUC_") ~= nil } end end
LAB.clothset = function(p, v, only) local n, ok1 = 0, 0 for _, c in ipairs(LAB.cloth) do if not only or c.prop then n = n + 1 pcall(c.x.call, c.x, "set_" .. p, v) local ok, r = pcall(c.x.call, c.x, "get_" .. p) if ok and r == v then ok1 = ok1 + 1 end end end print(p, tostring(v), "stuck", ok1 .. "/" .. n) end
LAB.lod = function(pat, back)
  LAB.L = {} local stuck = 0
  for _, x in ipairs(LAB.find("via.render.Mesh")) do
    local r = x:call("get_GameObject"):call("get_Transform")
    for i = 1, 12 do local p = r:call("get_Parent") if not p then break end r = p end
    local c = x:call("get_LodCount")
    if c > 1 and r:call("get_GameObject"):call("get_Name"):match(pat) then
      LAB.L[#LAB.L + 1] = { x:add_ref(), x:call("get_LodMode"), x:call("get_LodLevel") }
      local want = math.max(0, c - back) x:call("set_LodMode", 1) x:call("set_LodLevel", want)
      if x:call("get_LodLevel") == want then stuck = stuck + 1 end
    end
  end
  print("lod", pat, "stuck", stuck .. "/" .. #LAB.L)
end
LAB.lodback = function() for _, l in ipairs(LAB.L) do pcall(l[1].call, l[1], "set_LodLevel", l[3]) pcall(l[1].call, l[1], "set_LodMode", l[2]) end end
LAB.moon = function(on) local d = LAB.find("via.render.DirectionalLight")[1] d:call("set_ShadowEnable", on) print("moon shadow", d:call("get_ShadowEnable")) end
print("tools ready, cloth", #LAB.cloth)