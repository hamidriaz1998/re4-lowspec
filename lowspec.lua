-- RE4 Low Spec: turns off costly rendering work that the options menu can't reach.
-- Insert opens the REFramework menu (Script Generated UI > Low Spec).
-- F8 switches the whole mod on or off, F9 benchmarks every tweak at the current spot.
if reframework:get_game_name() ~= "re4" then return end

local CONFIG = "lowspec.json"
local RESULTS = "lowspec_bench.json"
local SCAN_INTERVAL = 1.0   -- seconds between scans for newly loaded lights and effects
local SETTLE, MEASURE = 3.0, 4.0
local VK_F8, VK_F9 = 0x77, 0x78

-- Post effects such as fog and bloom are left alone on purpose: the game rewrites
-- them constantly, so switching them off makes the picture flicker.
-- "globals" are engine-wide properties, "comps" are properties of scene components.
local tweaks = {
  { id = "shadow_cache", on = true, label = "Cache static shadows",
    globals = { { "config", "ShadowCacheEnable", true } } },
  { id = "sun_shadow", on = true, label = "No sun or moon shadows",
    comps = { { "via.render.DirectionalLight", "ShadowEnable", false } } },
  { id = "cloth", on = true, label = "No cloth simulation (banners, skirts)",
    comps = { { "via.dynamics.GpuCloth", "Enabled", false } } },
  { id = "fog_volumes", on = true, label = "No local fog volumes",
    comps = { { "via.render.VolumetricFog", "Enabled", false } } },
  -- Do not add renderer AsyncEnable=false: it is faster only because scene lighting breaks.
  { id = "light_shadows", on = true, label = "No shadows from torches and lamps",
    comps = { { "via.render.SpotLight", "ShadowEnable", false }, { "via.render.PointLight", "ShadowEnable", false },
              { "via.render.IESLight", "ShadowEnable", false }, { "via.render.CapsuleSpotLight", "ShadowEnable", false } } },
  -- Do not hide via.landscape.Foliage objects: the game then never finishes loading.
  -- Forcing lower detail on characters was tried and dropped: finding them costs more than it saves.
  -- These two help only when they are on from startup; switching them live changes little.
  { id = "shadow_lowest", on = true, label = "Lowest shadow quality",
    globals = { { "config", "ShadowQuality", 0 } } },
  { id = "mesh_lowest", on = true, label = "Lowest mesh detail",
    globals = { { "config", "MeshQuality", 0 } } },
  { id = "dynamic_shadows", on = false, label = "No dynamic shadows at all",
    globals = { { "config", "DynamicShadowEnable", false } } },
}

local settings = { enabled = true }
for _, t in ipairs(tweaks) do settings[t.id] = t.on end
local stored = json.load_file(CONFIG)
if type(stored) == "table" then
  for k in pairs(settings) do if type(stored[k]) == "boolean" then settings[k] = stored[k] end end
end
local function save() json.dump_file(CONFIG, settings) end

local renderer_type = sdk.find_type_definition("via.render.Renderer")
local scene_type = sdk.find_type_definition("via.SceneManager")
local bench, last_scan, last_error = nil, 0, nil

local function get_global(target, prop)
  local r = sdk.get_native_singleton("via.render.Renderer")
  if not r then return nil end
  if target == "renderer" then return sdk.call_native_func(r, renderer_type, "get_" .. prop) end
  local cfg = sdk.call_native_func(r, renderer_type, "get_RenderConfig")
  return cfg and cfg:call("get_" .. prop)
end

local function set_global(target, prop, value)
  local r = sdk.get_native_singleton("via.render.Renderer")
  if target == "renderer" then
    sdk.call_native_func(r, renderer_type, "set_" .. prop, value)
  else
    sdk.call_native_func(r, renderer_type, "get_RenderConfig"):call("set_" .. prop, value)
  end
end

local function find_components(type_name)
  local mgr = sdk.get_native_singleton("via.SceneManager")
  local scene = mgr and sdk.call_native_func(mgr, scene_type, "get_CurrentScene")
  local found = scene and scene:call("findComponents(System.Type)", sdk.typeof(type_name))
  return found and found:get_elements() or {}
end

local function update_global(g, active)
  local target, prop, value = g[1], g[2], g[3]
  local current = get_global(target, prop)
  if current == nil then return end
  if active then
    if current ~= value then
      if g.original == nil then g.original = current end
      set_global(target, prop, value)
    end
  elseif g.original ~= nil then
    set_global(target, prop, g.original)
    g.original = nil
  end
end

-- g.changed holds the addresses of components this mod switched off, so that
-- anything the game itself had off stays off when a tweak is disabled again.
local function update_comps(c, active)
  if not active and not c.changed then return end
  local type_name, prop, value = c[1], c[2], c[3]
  local changed, seen = {}, 0
  for _, comp in ipairs(find_components(type_name)) do
    seen = seen + 1
    local address = comp:get_address()
    if active then
      if comp:call("get_" .. prop) ~= value then
        comp:call("set_" .. prop, value)
        changed[address] = true
      elseif c.changed and c.changed[address] then
        changed[address] = true
      end
    elseif c.changed[address] then
      comp:call("set_" .. prop, not value)
    end
  end
  c.seen = seen
  c.changed = active and changed or nil
end

local function is_active(t)
  if bench then
    if bench.active == "none" then return false end
    if bench.active == "all" then return settings[t.id] end
    -- Everything is measured on top of the shadow cache, which dwarfs the rest.
    return t.id == "shadow_cache" or t.id == bench.active
  end
  return settings.enabled and settings[t.id]
end

local function guarded(fn, item, active)
  local ok, err = pcall(fn, item, active)
  if ok then return end
  item.broken = true -- one bad property must not spam errors every second
  last_error = tostring(item[1]) .. "." .. tostring(item[2]) .. ": " .. tostring(err)
  log.error("[lowspec] " .. last_error)
end

local function apply_all()
  for _, t in ipairs(tweaks) do
    local active = is_active(t)
    for _, g in ipairs(t.globals or {}) do if not g.broken then guarded(update_global, g, active) end end
    for _, c in ipairs(t.comps or {}) do if not c.broken then guarded(update_comps, c, active) end end
  end
end

local function touched(t)
  local parts = {}
  for _, g in ipairs(t.globals or {}) do
    parts[#parts + 1] = g[2] .. (g.broken and "=ERROR" or (" was " .. tostring(g.original)))
  end
  for _, c in ipairs(t.comps or {}) do
    local n = 0
    for _ in pairs(c.changed or {}) do n = n + 1 end
    parts[#parts + 1] = c[1]:match("[^.]+$") .. (c.broken and "=ERROR" or (" " .. n .. "/" .. tostring(c.seen)))
  end
  return table.concat(parts, ", ")
end

local function start_bench()
  local steps = { { "none", base = true } }
  for _, t in ipairs(tweaks) do
    steps[#steps + 1] = { t.id, t }
    steps[#steps + 1] = { "shadow_cache", base = true }
  end
  steps[#steps + 1] = { "all" }
  bench = { steps = steps, index = 0, results = {}, phase_end = 0, measuring = false }
end

local function next_step(now)
  bench.index = bench.index + 1
  local step = bench.steps[bench.index]
  if not step then
    json.dump_file(RESULTS, bench.results)
    log.info("[lowspec] benchmark finished")
    local results = bench.results
    bench = nil
    apply_all()
    return results
  end
  bench.active, bench.measuring = step[1], false
  bench.phase_end = now + SETTLE
  apply_all()
end

local last_results
local function update_bench(now)
  if bench.index == 0 then next_step(now) return end
  if bench.measuring then
    bench.frames = bench.frames + 1
    if now < bench.phase_end then return end
    local step = bench.steps[bench.index]
    local ms = (now - bench.started) * 1000 / bench.frames
    if step.base then
      bench.base = ms
    else
      table.insert(bench.results, { tweak = step[1], base_ms = bench.base, ms = ms,
        saved_ms = bench.base - ms, touched = step[2] and touched(step[2]) or "" })
    end
    last_results = next_step(now) or last_results
  elseif now >= bench.phase_end then
    bench.measuring, bench.frames, bench.started = true, 0, now
    bench.phase_end = now + MEASURE
  end
end

local held = {}
local function pressed(key)
  local down = reframework:is_key_down(key)
  local hit = down and not held[key]
  held[key] = down
  return hit
end

-- Frame-time log: one line per 10 seconds of play, kept in reframework/data/lowspec_frames.json.
local frames, frame_log, last_frame = {}, {}, nil
local function log_frame(now)
  if last_frame then frames[#frames + 1] = (now - last_frame) * 1000 end
  last_frame = now
  local total = 0
  if #frames % 60 ~= 0 then return end
  for _, ms in ipairs(frames) do total = total + ms end
  if total < 10000 then return end
  table.sort(frames)
  frame_log[#frame_log + 1] = { at = os.date("%H:%M:%S"), fps = math.floor(1000 * #frames / total + 0.5),
    slowest_5pct_ms = frames[math.floor(#frames * 0.95)], slowest_1pct_ms = frames[math.floor(#frames * 0.99)] }
  if #frame_log > 1000 then table.remove(frame_log, 1) end
  json.dump_file("lowspec_frames.json", frame_log)
  frames, last_frame = {}, nil
end

re.on_frame(function()
  local now = os.clock()
  log_frame(now)
  if pressed(VK_F8) and not bench then
    settings.enabled = not settings.enabled
    save()
    apply_all()
  end
  if pressed(VK_F9) and not bench then start_bench() end
  if bench then
    update_bench(now)
    -- Scan only while settling, so that scans never count towards a measurement.
    if not bench or bench.measuring then return end
  end
  if now - last_scan >= SCAN_INTERVAL then
    last_scan = now
    apply_all()
  end
end)

re.on_draw_ui(function()
  if not imgui.tree_node("Low Spec") then return end
  local dirty, changed = false, false
  changed, settings.enabled = imgui.checkbox("Enabled (F8)", settings.enabled)
  dirty = dirty or changed
  for _, t in ipairs(tweaks) do
    changed, settings[t.id] = imgui.checkbox(t.label, settings[t.id])
    dirty = dirty or changed
  end
  if dirty then save() if not bench then apply_all() end end
  if bench then
    imgui.text(string.format("Benchmark: step %d of %d, stand still", bench.index, #bench.steps))
  elseif imgui.button("Benchmark this spot (F9)") then
    start_bench()
  end
  for _, r in ipairs(last_results or {}) do
    imgui.text(string.format("%-16s %6.1f ms -> %6.1f ms  (%+.1f)", r.tweak, r.base_ms, r.ms, -r.saved_ms))
  end
  if last_error then imgui.text("Last error: " .. last_error) end
  imgui.tree_pop()
end)

re.on_script_reset(function()
  settings.enabled = false
  bench = nil
  apply_all()
end)
