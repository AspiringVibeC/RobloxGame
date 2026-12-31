-- One anchored driver per boat keeps collision and visible planking together.
local env = script.Parent
local swell = require(env.Swell)
local hulls = {}
for _,boat in env.Parent.Boats:GetChildren() do
	local base = boat:GetAttribute("RestFrame")
	if not base then continue end
	local driver = boat:FindFirstChild("Sole")
	local cleat = base*Vector3.new(0,3.29,-boat:GetAttribute("HalfLength"))
	local lines = {}
	for _,part in boat:GetDescendants() do
		if not part:IsA("BasePart") or part == driver then continue end
		if part.Name == "Laid hemp" then
			-- Preserve the original slack and pin the other end at the dock.
			local half = part.CFrame.RightVector*(part.Size.X*.5)
			local a,b = part.Position-half,part.Position+half
			if (b-cleat).Magnitude < (a-cleat).Magnitude then a,b=b,a end
			table.insert(lines,{part=part,a=a,b=b})
		else
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = driver,part
			weld.Parent = driver
			part.Anchored = false
		end
	end
	table.sort(lines,function(a,b) return (a.a-cleat).Magnitude < (b.a-cleat).Magnitude end)
	local offset = base:ToObjectSpace(driver.CFrame)
	boat.PrimaryPart = driver
	driver.PivotOffset = offset:Inverse()
	table.insert(hulls, function(t)
		local pose = swell.pose(base,t)
		driver.CFrame = pose*offset
		local delta = pose:PointToWorldSpace(base:PointToObjectSpace(cleat))-cleat
		for i,line in lines do
			local a = line.a + delta*(1-(i-1)/#lines)
			local b = line.b + delta*(1-i/#lines)
			line.part.CFrame = CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0)
		end
	end)
end
local start = workspace:GetServerTimeNow()
env:SetAttribute("SwellStart",start)
game:GetService("RunService").PreSimulation:Connect(function()
	local t = workspace:GetServerTimeNow()-start
	for _,update in hulls do update(t) end
end)
