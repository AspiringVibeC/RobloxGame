local l=game.Lighting
l.ClockTime=15.38
l.GeographicLatitude=5
l.Brightness=2.44
l.GlobalShadows=true
l.ShadowSoftness=.42
l.ExposureCompensation=.11
l.Ambient=rgb(97,103,112)
l.OutdoorAmbient=rgb(135,146,158)
l.EnvironmentDiffuseScale=.39
l.EnvironmentSpecularScale=.53
l.ColorShift_Top=rgb(177,132,71)
l.ColorShift_Bottom=rgb(33,43,51)
local function effect(class)
	local v=l:FindFirstChildOfClass(class) or Instance.new(class)
	v.Parent=l
	return v
end
local a=effect("Atmosphere")
a.Density=.237
a.Offset=.18
a.Color=rgb(166,176,172)
a.Decay=rgb(116,108,100)
a.Haze=2.45
a.Glare=.16
local cc=effect("ColorCorrectionEffect")
cc.Name="Salt air"
cc.TintColor=rgb(251,246,239)
cc.Contrast=.075
cc.Saturation=-.165
cc.Brightness=.006
local bloom=effect("BloomEffect")
bloom.Intensity=.13
bloom.Threshold=1.75
bloom.Size=25
local T=workspace.Terrain
local clouds=T:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Cover=.735
clouds.Density=.82
clouds.Color=rgb(165,166,162)
clouds.Parent=T
T.WaterColor=rgb(5,43,45)
T.WaterWaveSize=.23
T.WaterWaveSpeed=8
T.WaterReflectance=.12
T.WaterTransparency=.7
for _,pair in {{root.Lighting,l},{root.Atmosphere,a},{root.Ocean,T},{root.Terrain,T},{root.Paths,T},{root.Beaches,T},{root.Lagoon,T}} do
	local ref=pair[1]:FindFirstChild("Environment") or Instance.new("ObjectValue")
	ref.Name="Environment"
	ref.Value=pair[2]
	ref.Parent=pair[1]
end
pcall(function() l.LightingStyle=Enum.LightingStyle.Realistic end)
