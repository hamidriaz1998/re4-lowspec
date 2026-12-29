-- Read-only probe: dumps method signatures and enum values, changes nothing.
local out = { types = {}, enums = {}, missing = {} }
local types = {
  "via.render.VolumetricFogControl", "via.render.LightShaft", "via.render.Fog",
  "via.render.SpotLight", "via.render.PointLight", "via.render.ProjectionSpotLight",
  "via.render.DirectionalLight", "via.render.CapsuleSpotLight", "via.render.IESLight",
  "via.render.ShadowQualityControl", "via.render.SSAOControl", "via.render.SSRControl",
  "via.render.Renderer", "via.render.RenderConfig", "via.landscape.Foliage",
  "via.landscape.FoliageManager", "via.render.Mesh", "via.render.Strands",
  "via.render.LocalCubemap", "via.render.SoftBloom", "via.render.GeometryAOControl",
  "via.render.VolumetricFog", "chainsaw.GlobalVolumetricFogSetter",
  "chainsaw.VolumetricFogFadeController", "chainsaw.posteffect.GlobalVolumetricFogController",
  "chainsaw.OptionManager", "share.AppGraphicsOptionControllerForPC",
  "chainsaw.GraphicsSettingElementApplierShadowQuality",
  "chainsaw.GraphicsSettingElementApplierMesh",
  "chainsaw.GraphicsSettingElementApplierEffectVolume",
}
local enums = {
  "chainsaw.option.OptionControlSettingHudId_Cp1021",
  "chainsaw.option.AppRegion",
  "chainsaw.OptionManager.TextChangeFadeControl.Phase",
  "via.render.RenderConfig.AntiAliasingType",
  "chainsaw.option.FSR1QualityType",
  "via.render.RenderConfig.StrandShadingQuality",
  "chainsaw.GraphicsSettingValueRaytracing",
  "via.render.RenderConfig.LensDistortionSetting",
  "chainsaw.option.OptionKind",
  "chainsaw.GraphicsSettingValueResolution",
  "chainsaw.option.AppLanguage",
  "chainsaw.option.PCGraphicsPresetType",
  "via.render.RenderConfig.OptionSetting",
  "chainsaw.GraphicsSettingValueStrandHair",
  "via.render.RenderConfig.DeinterlaceType",
  "chainsaw.GraphicsSettingValueSSSSS",
  "via.render.RenderConfig.UpscaleAlgorithm",
  "via.render.RenderConfig.Quality",
  "chainsaw.GraphicsSettingValueBaseQuality",
  "via.render.RenderConfig.DownsamplerType",
  "chainsaw.option.OptionID",
  "chainsaw.option.FSR2QualityType",
  "chainsaw.option.OptionPreset.PresetType",
  "via.render.RenderConfig.FramerateType",
  "via.render.RenderConfig.RenderingMethod",
  "via.render.RenderConfig.VRSType",
  "via.render.RenderConfig.SharpnessType",
  "chainsaw.GraphicsSettingValueFrameRule",
  "chainsaw.option.OptionControlSettingHudId",
  "via.render.MeshLodQualityMode", "via.render.LightImportantLevel",
  "via.render.VfxSubsceneResolutionType", "via.render.LightCullingResolution",
}

local function dump_type(name)
  local td = sdk.find_type_definition(name)
  if not td then table.insert(out.missing, name) return end
  local list = {}
  for _, m in ipairs(td:get_methods()) do
    local params = {}
    for _, p in ipairs(m:get_param_types()) do table.insert(params, p:get_full_name()) end
    local ret = m:get_return_type()
    table.insert(list, m:get_name() .. "(" .. table.concat(params, ",") .. "):" .. (ret and ret:get_full_name() or "?"))
    -- Collect the enums that setters take, so their values are known as well.
    for _, p in ipairs(m:get_param_types()) do
      if p:is_a("System.Enum") then enums[#enums + 1] = p:get_full_name() end
    end
  end
  out.types[name] = list
end

local function dump_enum(name)
  if out.enums[name] then return end
  local td = sdk.find_type_definition(name)
  if not td then return end
  local values = {}
  for _, f in ipairs(td:get_fields()) do
    if f:is_static() then
      local ok, v = pcall(f.get_data, f, nil)
      if ok then values[f:get_name()] = tostring(v) end
    end
  end
  out.enums[name] = values
end

for _, t in ipairs(types) do
  local ok, err = pcall(dump_type, t)
  if not ok then table.insert(out.missing, t .. ": " .. tostring(err)) end
end
for _, e in ipairs(enums) do pcall(dump_enum, e) end
json.dump_file("lowspec_probe.json", out)
log.info("[lowspec probe] done")
