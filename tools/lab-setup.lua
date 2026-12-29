LAB.off = function(t)
  LAB.saved = {}
  for _, x in ipairs(LAB.find(t)) do if x:call("get_Enabled") then x:call("set_Enabled", false) LAB.saved[#LAB.saved + 1] = x:add_ref() end end
  print("n=" .. #LAB.saved)
end
LAB.on = function() for _, x in ipairs(LAB.saved) do pcall(x.call, x, "set_Enabled", true) end LAB.saved = {} end
LAB.hide = function(t)
  LAB.hidden = {}
  for _, x in ipairs(LAB.find(t)) do
    local g = x:call("get_GameObject")
    if g and g:call("get_DrawSelf") then g:call("set_DrawSelf", false) LAB.hidden[#LAB.hidden + 1] = g:add_ref() end
  end
  print("n=" .. #LAB.hidden)
end
LAB.show = function() for _, g in ipairs(LAB.hidden) do pcall(g.call, g, "set_DrawSelf", true) end LAB.hidden = {} end
print("ready")