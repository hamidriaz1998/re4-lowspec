local names = {}
local scene_t = sdk.typeof("via.Component")
local st = sdk.find_type_definition("via.SceneManager")
local sc = sdk.call_native_func(sdk.get_native_singleton("via.SceneManager"), st, "get_CurrentScene")
for _, c in ipairs(sc:call("findComponents(System.Type)", scene_t):get_elements()) do
  local n = c:get_type_definition():get_full_name()
  if n:match("^via%.") then names[n] = (names[n] or 0) + 1 end
end
local l = {} for n, c in pairs(names) do l[#l + 1] = n .. "=" .. c end table.sort(l)
print(table.concat(l, " "))