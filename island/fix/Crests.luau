-- Local, low-contrast streaks pick up the same swell as the skiffs.
local env = script.Parent
local swell = require(env:WaitForChild("Swell"))
local root = env.Parent
local folder = root:WaitForChild("WaterEffects")
local start = env:GetAttribute("SwellStart")
while not start do
	env:GetAttributeChangedSignal("SwellStart"):Wait()
	start = env:GetAttribute("SwellStart")
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {workspace.Terrain,root:WaitForChild("Cliffs")}
local function wet(p)
	local hit = workspace:Raycast(p+Vector3.yAxis*100,-Vector3.yAxis*110,params)
	return hit and hit.Material == Enum.Material.Water
end
local anchor = Instance.new("Part")
anchor.Name = "Swell glints"
anchor.Anchored = true
anchor.CanCollide,anchor.CanTouch,anchor.CanQuery = false,false,false
anchor.Transparency = 1
anchor.CollisionGroup = "WaterEffects"
anchor.Parent = folder
local active = {}
local function make(x,z)
	local mid = Vector3.new(x+math.noise(x*.04,z*.05)*16,0,z+math.noise(z*.06,x*.02)*12)
	local span = Vector3.new(8+math.noise(x*.03,z*.02)*5,0,.7)
	if not (wet(mid) and wet(mid-span) and wet(mid+span)) then return false end
	local a,b = Instance.new("Attachment"),Instance.new("Attachment")
	a.Parent,b.Parent = anchor,anchor
	local beam = Instance.new("Beam")
	beam.Name = "Reflected sky"
	beam.Attachment0,beam.Attachment1 = a,b
	beam.Color = ColorSequence.new(Color3.fromRGB(118,169,159))
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.36,.84),
		NumberSequenceKeypoint.new(.65,.9),NumberSequenceKeypoint.new(1,1)})
	beam.LightInfluence = .7
	beam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength,beam.TextureSpeed = 1,0
	beam.CurveSize0,beam.CurveSize1 = 5,5
	beam.Parent = anchor
	return {mid=mid,span=span,a=a,b=b,beam=beam}
end
local previous
local function refresh(cell)
	for key,line in active do
		if (cell-key).Magnitude>6 then
			if line then line.beam:Destroy() line.a:Destroy() line.b:Destroy() end
			active[key]=nil
		end
	end
	for x=-5,5 do
		for z=-5,5 do
			local key = cell+Vector3.new(x,0,z)
			if active[key]==nil then active[key]=make(key.X*26,key.Z*19) end
		end
	end
	previous=cell
end
local left = CFrame.Angles(0,-.29,0)*CFrame.Angles(-math.pi/2,0,0)
local right = CFrame.Angles(0,.17,0)*CFrame.Angles(-math.pi/2,0,0)
game:GetService("RunService").PreRender:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local p = cam.CFrame.Position
	local cell = Vector3.new(math.round(p.X/26),0,math.round(p.Z/19))
	if cell~=previous then refresh(cell) end
	local t = workspace:GetServerTimeNow()-start
	for _,v in active do
		if not v then continue end
		local h = swell.height(v.mid,t)
		local strength = math.clamp(h*2.1,0,1)*math.clamp((90-(p-v.mid).Magnitude)/28,0,1)
		v.beam.Enabled = strength>.02
		if strength>.02 then
			local shift = Vector3.new(0,h*.83,0)
			v.a.CFrame = CFrame.new(v.mid-v.span+shift)*left
			v.b.CFrame = CFrame.new(v.mid+v.span+shift)*right
			v.beam.Width0,v.beam.Width1 = strength*1.85,strength*.8
		end
	end
end)
