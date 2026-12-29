local cam for _, o in ipairs(LAB.find("via.render.RenderOutput")) do local g = o:call("get_GameObject") if g:call("get_Name") == "MainCamera" then cam = g:call("get_Transform"):call("get_Position") end end
local seen, d = {}, {}
for _, x in ipairs(LAB.find("via.render.Mesh")) do local r = x:call("get_GameObject"):call("get_Transform") for i = 1, 12 do local p = r:call("get_Parent") if not p then break end r = p end
  local n = r:call("get_GameObject"):call("get_Name") if n:match("^ch1") and not seen[r:get_address()] then seen[r:get_address()] = true local p = r:call("get_Position") d[#d + 1] = math.floor(math.sqrt((p.x-cam.x)^2 + (p.y-cam.y)^2 + (p.z-cam.z)^2)) end end
table.sort(d) print("enemies " .. #d .. " at m: " .. table.concat(d, " "))