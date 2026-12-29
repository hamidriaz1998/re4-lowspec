-- Puts Leon two metres from the closest standing enemy.
local ctx = sdk.get_managed_singleton("chainsaw.CharacterManager"):call("getPlayerContextRef")
local body = ctx:call("get_BodyGameObject") local pt = body:call("get_Transform") local pp = pt:call("get_Position")
local best, bd, seen = nil, 1e9, {}
for _, x in ipairs(LAB.find("via.render.Mesh")) do local r = x:call("get_GameObject"):call("get_Transform") for i = 1, 12 do local p = r:call("get_Parent") if not p then break end r = p end
  if r:call("get_GameObject"):call("get_Name"):match("^ch1") and not seen[r:get_address()] then seen[r:get_address()] = true
    local p = r:call("get_Position") local d = (p.x-pp.x)^2 + (p.y-pp.y)^2 + (p.z-pp.z)^2 if d < bd then best, bd = p, d end end end
print("player", body:call("get_Name"), string.format("%.1f %.1f %.1f", pp.x, pp.y, pp.z), "nearest", math.sqrt(bd))
local t = Vector3f.new(best.x + 1.5, best.y + 0.2, best.z + 1.5)
pt:call("set_Position", t)
local cc = body:call("getComponent(System.Type)", sdk.typeof("via.physics.CharacterController")) if cc then pcall(cc.call, cc, "warp") print("controller warped") end