_G.LAB.t = {}
if not LAB.timer then
  _G.LAB.timer = true
  local prev
  re.on_frame(function()
    local now = os.clock()
    if prev and #LAB.t < 400 then LAB.t[#LAB.t + 1] = (now - prev) * 1000 end
    prev = now
  end)
end
local c = LAB.cfg()
print("framerate setting", c:call("get_FramerateSetting"), "vsync", c:call("get_VSync"), "sync interval", LAB.r("SyncInterval"), "delay render", LAB.r("DelayRenderEnable"))
local app = sdk.get_native_singleton("via.Application")
local at = sdk.find_type_definition("via.Application")
for _, m in ipairs{"get_MaxFps","get_TargetFps","get_BaseFps","get_FrameTimeMillisecond"} do local ok, v = pcall(sdk.call_native_func, app, at, m) print(m, ok and v) end