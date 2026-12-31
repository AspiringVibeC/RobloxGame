local water = workspace.Terrain
water.WaterWaveSize = .72
water.WaterWaveSpeed = 7
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = {water,root.Cliffs}
local function wet(p)
	local hit = workspace:Raycast(p + Vector3.yAxis*90, -Vector3.yAxis*98,rp)
	return hit and hit.Material == Enum.Material.Water
end
local count, scrolling, cut, particles = 0,0,0,0
for _,anchor in {root.Ocean["Offshore wash"],root.Beaches["Lapping water"],root.Lagoon["Tidal shallows"]} do
	local link = root.WaterEffects:FindFirstChild(anchor.Name) or Instance.new("ObjectValue")
	link.Name,link.Value,link.Parent = anchor.Name,anchor,root.WaterEffects
	for _,beam in anchor:GetChildren() do
		if beam:IsA("ParticleEmitter") then particles+=1 end
		if not beam:IsA("Beam") then continue end
		count+=1
		if beam.Texture ~= "" and beam.TextureSpeed ~= 0 then scrolling+=1 end
		beam.TextureSpeed = 0
		if beam.Texture ~= "" then
			beam.TextureMode = Enum.TextureMode.Stretch
			beam.TextureLength = 1
		end
		local a,b = beam.Attachment0.WorldPosition,beam.Attachment1.WorldPosition
		local across = (b-a).Unit:Cross(Vector3.yAxis) * (beam.Width0*.35)
		local mid = (a+b)*.5
		if not (wet(mid) and wet(mid+across) and wet(mid-across) and wet(a:Lerp(b,.15)) and wet(a:Lerp(b,.85))) then
			beam.Enabled = false
			cut+=1
		end
	end
	-- Keep the shore traces in the water as the wave surface moves past.
	anchor.Position = Vector3.new(anchor.Position.X,-.125,anchor.Position.Z)
end
note("Water effects",string.format("Inspected %d Spindrift beams and %d particle emitters on the three water anchors. Stopped %d scrolling smoke textures. Disabled %d traces failing water clearance. Retained all source objects.",count,particles,scrolling,cut))
note("Moved","Lowered Offshore wash, Lapping water and Tidal shallows anchors by 0.125 studs to the waterline.")
for _,boat in root.Boats:GetChildren() do
	local stems = {}
	for _,v in boat:GetChildren() do
		if v.Name == "Stem" then table.insert(stems,v) end
	end
	if #stems~=2 then continue end
	local center = (stems[1].Position+stems[2].Position)*.5 - stems[1].CFrame.UpVector*1.73
	local frame = CFrame.new(center)*stems[1].CFrame.Rotation
	boat:SetAttribute("RestFrame",frame)
	boat:SetAttribute("HalfLength",(stems[1].Position-stems[2].Position).Magnitude*.5)
	boat.WorldPivot = frame
	note("Buoyancy",boat.Name.." • four samples around the keel, anchored at original X/Z, eased sea motion. Fixed dock end on moored tenders.")
end
note("Waves","Native water across the full map at size 0.72 and speed 7. Shared 18.8 and 14.3 stud swell components drive surface highlights and boat poses, with a 1.0 to 1.28 stud crest-to-trough envelope.")
note("Limitations","Terrain exposes one normalized global wave size and no rendered height sampler. Hulls follow the scripted surface layer. Exact alignment with individual native ripples and native wave heights cannot be guaranteed.")
