-- Studio Edit pass. Keep the existing load-bearing surfaces and leave trim decorative.
do
	local V = Vector3.new
	local core = {}
	for _,name in {"Joists","Floor","Footing","Corner post","Wall core","Jamb","Lintel",
		"Door","Open door","Support","Roof deck","Tread","Stanchion","Gable plank"} do
		core[name] = true
	end
	for _,hut in root.Village:GetChildren() do
		local boxes,drums,steps,walls,posts = 0,0,0,0,0
		local door,coil,crate
		for _,p in hut:GetDescendants() do
			if not p:IsA("BasePart") then continue end
			local name = p.Name
			if core[name] then
				solid(p,"WorldStatic")
				if name=="Door" or name=="Open door" then door=name end
				if name=="Tread" then steps+=1 end
				if name=="Wall core" then walls+=1 end
				if name=="Stanchion" then posts+=1 end
			elseif name=="Box" then
				solid(p,"WalkableProps")
				boxes+=1
				if math.abs(p.Size.X-3.12)<.005 then crate=p end
			elseif name=="Cask" and p.Size.X>1 then
				-- Solid upright cylinder and wider waist. Thin hoops remain cosmetic.
				solid(p,"WalkableProps")
				if p.Size.X>3 then drums+=1 end
			elseif name=="Hemp" then
				coil=p
			end
		end
		if coil and crate then
			local f=crate.CFrame*CFrame.new(0,crate.Size.Y/2+.15,0)*CFrame.Angles(0,0,math.pi/2)
			local disk=proxy(crate.Parent,"Hemp coil core",f,V(.30,2.13,2.13),"WalkableProps")
			disk.Shape=Enum.PartType.Cylinder
		end
		note("Huts",string.format("%s • %d wall cores, %d steps, %s, %d shade posts, %d crates, %d barrels, %d coil. Existing doorway width retained.",
			hut.Name,walls,steps,door=="Open door" and "open entrance" or "shut door",posts,boxes,drums,coil and crate and 1 or 0))
	end

	-- Each straight warp supplies a segment of the collision curtain. Use actual
	-- strand endpoints so the lower edge follows the hanging mesh and its sag.
	local soil=RaycastParams.new()
	soil.FilterType=Enum.RaycastFilterType.Include
	soil.FilterDescendantsInstances={workspace.Terrain}
	soil.IgnoreWater=true
	for _,net in root.Props:GetChildren() do
		if net.Name~="Drying seine" then continue end
		local poles,warps={},{}
		for _,p in net:GetChildren() do
			if p.Name=="Pole" then table.insert(poles,p) end
			if p.Name=="Warp" then table.insert(warps,p) end
		end
		if #poles~=2 or #warps<2 then
			note("Issues","Unexpected drying seine frame at "..tostring(net:GetPivot().Position))
			continue
		end
		local mid=(poles[1].Position+poles[2].Position)/2
		if math.abs(mid.X-11)<.15 and math.abs(mid.Z+107)<.15 then
			-- Original spread x=4.5..17.5 crosses the Net shed stair approach.
			-- Re-bed both pole ends in the verge between the two dirt trails.
			local bed=workspace:Raycast(V(21.5,120,-106.4),V(0,-150,0),soil)
			if bed then
				local old=workspace:Raycast(V(mid.X,120,mid.Z),V(0,-150,0),soil)
				local shift=V(21.5-mid.X,bed.Position.Y-old.Position.Y,-106.4-mid.Z)
				net:PivotTo(net:GetPivot()+shift)
				note("Moved",string.format("Drying seine by Net shed, (11, -107) to (21.5, -106.4), height change %+.2f studs. Clears the approach at (7.8, -108.7).",shift.Y))
				mid+=shift
			end
		end
		for _,pole in poles do solid(pole,"WalkableProps") end
		local across=(poles[2].Position-poles[1].Position).Unit
		table.sort(warps,function(a,b) return a.Position:Dot(across)<b.Position:Dot(across) end)
		local width=math.abs((warps[#warps].Position-warps[1].Position):Dot(across))/(#warps-1)
		for i,w in warps do
			local up=w.CFrame.RightVector
			local axis=up:Cross(across):Cross(up).Unit
			local f=CFrame.fromMatrix(w.Position,axis,up)
			proxy(net,"Seine panel "..i,f,V(width*1.16,w.Size.X,.21),"WalkableProps")
		end
		note("Huts",string.format("Drying seine near (%.1f, %.1f) • 2 solid poles and %d fitted curtain strips.",mid.X,mid.Z,#warps))
	end
end
