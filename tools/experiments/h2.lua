local b, s = {}, 0
for _, v in ipairs(LAB.t) do local k = math.floor(v / 4) * 4 b[k] = (b[k] or 0) + 1 s = s + v end
local ks = {} for k in pairs(b) do ks[#ks + 1] = k end table.sort(ks)
print("frames", #LAB.t, "avg", string.format("%.1f", s / #LAB.t))
for _, k in ipairs(ks) do print(k .. "-" .. (k + 4) .. "ms", b[k]) end
local l = {} for i = 1, 24 do l[i] = string.format("%.0f", LAB.t[i] or 0) end print(table.concat(l, " "))