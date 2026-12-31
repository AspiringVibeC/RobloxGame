do
	local V = Vector3.new
	local quay = root.Dock["Tide quay"]
	local pier = root.Dock["South pier"]
	local w = CFrame.new(57,5,-44) * CFrame.Angles(0,-math.atan2(50,58),0)
	local p = CFrame.new(103,5,15) * CFrame.Angles(0,-math.atan2(22,63),0)
	local caps = {["Cut end"]=true, Heartwood=true, Lashing=true}
	local checked, lowered = 0, 0
	local structure = {["Cross bearer"]=true, ["Cross brace"]=true, Knee=true}
	local props = {["Boarded chest"]=true, Staves=true, Bilge=true, Lid=true, ["Slatted lid"]=true}
	for _,piece in root.Dock:GetDescendants() do
		if not piece:IsA("BasePart") then continue end
		if props[piece.Name] then
			solid(piece,"WalkableProps")
		elseif piece.CanCollide or structure[piece.Name] then
			solid(piece,"WorldStatic")
		end
		if piece.Name ~= "Salt worn pile" then continue end
		checked += 1
		local q = w:PointToObjectSpace(piece.Position)
		local s = p:PointToObjectSpace(piece.Position)
		local top = piece.Position.Y + piece.Size.X/2
		local slip = math.abs(q.Z-20)<1 and (math.abs(q.X-12.65)<3 or math.abs(q.X-38)<3)
		local joint = math.abs(s.X)<5 and s.Z>-5 and s.Z<10
		if piece.Parent ~= quay or top <= 4.5 or not (slip or joint) then continue end

		-- These three posts occupy deck junctions. Keep their feet and the
		-- low mooring lines fixed, recessing only the crowns below the boards.
		local cut = top - 4.29
		local count = 0
		for _,cap in quay:GetChildren() do
			if caps[cap.Name] and (cap.Position - V(piece.Position.X,top,piece.Position.Z)).Magnitude < 1 then
				cap.CFrame -= Vector3.yAxis*cut
				count += 1
			end
		end
		local label = ("Tide quay pile at X %.2f Z %.2f"):format(piece.Position.X,piece.Position.Z)
		local oldLength = piece.Size.X
		piece.Size -= V(cut,0,0)
		piece.CFrame -= Vector3.yAxis*(cut/2)
		note("Resized",("%s length %.2f to %.2f"):format(label,oldLength,piece.Size.X))
		note("Moved",("%s center down %.2f, %d cap and lashing pieces down %.2f"):format(label,cut/2,count,cut))
		note("Path blockers",label.." recessed below "..(slip and "tender landing" or "south pier joint"))
		lowered += 1
	end
	note("Pillars",("%d piles inspected, %d recessed. Edge and below-deck supports retained."):format(checked,lowered))

	-- One low collision surface per coil avoids 32 tiny edges underfoot.
	for _,coil in {{quay,w*CFrame.new(4,0,15.6),1.46},{pier,p*CFrame.new(-5,.11,math.sqrt(63^2+22^2)-6),1.36},{pier,p*CFrame.new(5.6,.11,23),.97}} do
		local parent,frame,scale = table.unpack(coil)
		local strands = 0
		for _,part in parent:GetChildren() do
			if part.Name=="Rope coil" and (part.Position-frame.Position).Magnitude<3.5 then strands += 1 end
		end
		if strands==32 then
			local disk = proxy(parent,"Rope coil footing",frame*CFrame.new(0,.095,0)*CFrame.Angles(0,0,math.pi/2),V(.2,3.65*scale,3.65*scale),"WalkableProps")
			disk.Shape = Enum.PartType.Cylinder
		else
			note("Issues","Unexpected rope coil strand count on "..parent.Name)
		end
	end

	for _,boat in root.Boats:GetChildren() do
		if not boat:IsA("Model") then continue end
		local rails,sole = {},nil
		for _,part in boat:GetChildren() do
			if part.Name=="Sole" then sole=part end
			if part.Name=="Sheer rail" then table.insert(rails,part) end
		end
		if not sole or #rails~=24 then
			note("Issues","Kept original hull on unexpected geometry in "..boat.Name)
			continue
		end
		local frame = sole.CFrame
		local sides={{},{}}
		for _,rail in rails do
			local side = frame:PointToObjectSpace(rail.Position).X<0 and 1 or 2
			table.insert(sides[side],rail)
		end
		assert(#sides[1]==12 and #sides[2]==12,"Unpaired rails on "..boat.Name)
		for _,part in boat:GetChildren() do
			if part.Name=="Sole" or part.Name=="Thwart" or part.Name=="Stem" then
				solid(part,"Boats")
			elseif part.Name=="Clinker strake" or part.Name=="Sheer rail" then
				part.CanCollide=false
				part.CanQuery=false
				part.CanTouch=false
			end
		end
		-- Combine each pair of rail segments and six strakes into a single
		-- side panel. Follow actual gunwale endpoints, including beach tilt.
		local function z(point) return frame:PointToObjectSpace(point).Z end
		local function endpoint(part,sign)
			local v = part.CFrame.RightVector*part.Size.X*.5
			if v:Dot(frame.ZVector)<0 then v = -v end
			return part.Position + v*sign
		end
		for _,side in sides do
			table.sort(side,function(a,b) return z(a.Position)<z(b.Position) end)
			for i=1,12,2 do
				local a,b = endpoint(side[i],-1),endpoint(side[i+1],1)
				local mid = (a+b)/2
				local height = 2.72
				local c = CFrame.lookAt(mid,b,frame.UpVector) * CFrame.new(0,.1-height/2,0)
				proxy(boat,"Hull side",c,V(.79,height,(b-a).Magnitude+.08),"Boats")
			end
		end
		note("Reclassified",boat.Name.." retains its soles, thwarts and stems. 12 tapered side panels replace 96 individual rail and strake collisions. No horizontal relocation.")
	end
end
