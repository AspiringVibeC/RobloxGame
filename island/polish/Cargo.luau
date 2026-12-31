do
	local cf,V=CFrame.new,Vector3.new
	local rp=RaycastParams.new()
	rp.FilterType=Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances={workspace.Terrain,root.Dock}
	rp.RespectCanCollide=true
	rp.IgnoreWater=true
	local function bed(p)
		return workspace:Raycast(p+V(0,10,0),V(0,-30,0),rp).Position.Y
	end
	local function place(box,frame)
		box.Parent:PivotTo(frame*box.CFrame:ToObjectSpace(box.Parent:GetPivot()))
	end
	for _,hut in root.Village:GetChildren() do
		local lower,upper
		for _,m in hut.Supplies:GetChildren() do
			local b=m:FindFirstChild("Box")
			if b and math.abs(b.Size.Y-3.12)<.005 then lower=b end
			if b and math.abs(b.Size.Y-2.4)<.005 then upper=b end
		end
		if not lower then continue end
		local r=lower.Size.Y/2
		local base=lower.CFrame*cf(0,-r,0)
		local oldY=base.Y
		local slope=hut.Name=="South cottage"
		if slope then base=hut["Post and beam"].Floor.CFrame*cf(-8.25,0,11.55) end
		local lo,hi=math.huge,-math.huge
		for x=-1,1 do for z=-1,1 do
			local y=bed(base*V(x*r,0,z*r))
			lo=math.min(lo,y) hi=math.max(hi,y)
		end end
		local height=lo+.025
		if slope then
			height=hi+.18
			-- Level the load on sleepers cut into the bank, well outside the steps.
			local pad=hut.Supplies:FindFirstChild("Cargo sleepers") or Instance.new("Model")
			pad.Name="Cargo sleepers" pad.Parent=hut.Supplies
			for j=-1,1 do
				local style="Oak sill "..j
				local plank=pad:FindFirstChild(style) or Instance.new("Part")
				local bottom=math.huge
				for _,x in {-1.7,0,1.7} do for _,z in {-.55,0,.55} do
					bottom=math.min(bottom,bed(base*V(x,0,j*1.1+z))-.24)
				end end
				plank.Name=style plank.Anchored=true plank.CanTouch=false
				plank.Material=Enum.Material.Wood plank.Color=Color3.fromRGB(78+j*4,59+j*3,44+j*2)
				plank.Size=V(3.4,height-bottom,1.093)
				plank.CFrame=base*cf(0,(height+bottom)*.5-base.Y,j*1.1)
				plank.CollisionGroup="WalkableProps" plank.Parent=pad
			end
			note("Moved","South cottage crates shifted inward from the eroded lip onto three fitted oak sleepers.")
		elseif base.Y-lo<.08 then
			height=base.Y
		else
			note("Moved",string.format("%s crate base seated %.2f studs lower.",hut.Name,base.Y-height))
		end
		base+=V(0,height-base.Y,0)
		place(lower,base*cf(0,r,0))
		if upper then
			place(upper,base*cf(.025,2*r+.045+upper.Size.Y*.5,-.025)*CFrame.Angles(0,.09,0))
			note("Moved",hut.Name.." upper crate centered within lower battens.")
		else
			for _,p in hut.Supplies:GetChildren() do
				if p.Name=="Hemp" then
					p.CFrame+=V(0,height-oldY,0)
				end
			end
		end
	end
end
