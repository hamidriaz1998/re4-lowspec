if not LAB then
  _G.LAB = { n = 0 }
  re.on_frame(function() LAB.n = LAB.n + 1 end)
end
local rt = sdk.find_type_definition("via.render.Renderer")
LAB.r = function(p) return sdk.call_native_func(sdk.get_native_singleton("via.render.Renderer"), rt, "get_" .. p) end
LAB.sr = function(p, v) sdk.call_native_func(sdk.get_native_singleton("via.render.Renderer"), rt, "set_" .. p, v) end
LAB.cfg = function() return LAB.r("RenderConfig") end
LAB.find = function(t)
  local st = sdk.find_type_definition("via.SceneManager")
  local sc = sdk.call_native_func(sdk.get_native_singleton("via.SceneManager"), st, "get_CurrentScene")
  local a = sc:call("findComponents(System.Type)", sdk.typeof(t))
  return a and a:get_elements() or {}
end
for _, p in ipairs{"ImageQualityRate","SmallObjectCullingEnable","SmallObjectCullingRatio","DefaultShadowLodBias","AsyncEnable","OcclusionCullingCut","MicroPolygonOptiomization","MaxWindNum","SwingEnable","DisableLod","ReducedTransparentBuffer"} do
  local ok, v = pcall(LAB.r, p) print("R", p, v)
end
local c = LAB.cfg()
for _, p in ipairs{"ImageQualityRate","UpscaleType","AntiAliasing","MeshQuality","ShadowQuality","TextureQuality","SamplerQuality","SecondarySamplerQuality","AOSetting","SSRSetting","EffectVolume","VRSSetting","SharpnessSetting","SSSSSetting"} do
  local ok, v = pcall(c.call, c, "get_" .. p) print("C", p, v)
end
for _, p in ipairs{"getRenderingMethod","getUpscaleAlgorithm","getStrandShadingQuality"} do local ok, v = pcall(c.call, c, p) print("C", p, v) end
for _, t in ipairs{"Mesh","CompositeMesh","MultiInstanceMesh","Strands","Cloudscape","Cloudscape2","Atmosphere","Atmosphere2","SkyLight","LightProbes","ShallowWater","ShallowWater2","PartialShallowWater","VolumeDecal","RichDecal","LocalCubemap","IBL","Fog","DepthOfField","SSSSSControl","ToneMapping","SwingWind","Stars","StarrySky","Moon","DepthOcclusion","DistanceFieldManager","Primitive","CaptureToTexture","RenderTargetOperator","RenderOutput","GeometryAOControl","Fur","ShellFurMesh","GridFluid2D","WaterMesh","FSR2UpscalingInterface"} do
  local td = sdk.find_type_definition("via.render." .. t)
  local ok, l = pcall(LAB.find, "via.render." .. t)
  if ok and #l > 0 then
    local on = td:get_method("get_Enabled") and 0 or nil
    if on then for _, x in ipairs(l) do if x:call("get_Enabled") then on = on + 1 end end end
    print(t, #l, "enabled", on)
  end
end
for _, t in ipairs{"via.landscape.Foliage","via.landscape.Ground","via.effect.EffectPlayer"} do local ok, l = pcall(LAB.find, t) print(t, ok and #l) end