-- Trace the actual island/water interface, including the small offshore outcrops.
local rng=Random.new(331)
local function rnd(a,b) return rng:NextNumber(a,b) end
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances={workspace.Terrain,root.Cliffs}
local function wet(x,z)
	local hit=workspace:Raycast(V(x,124,z),V(0,-163,0),rp)
	return hit and hit.Material==M.Water or false
end
local function anchor(folder,label)
	local old=folder:FindFirstChild(label)
	if old then old:Destroy() end
	local p=part(folder,label,cf(0,0,0),V(.2,.2,.2),rgb(0,0,0),M.SmoothPlastic)
	p.Transparency=1
	p.CastShadow=false
	return p
end
local surf=anchor(root.Ocean,"Offshore wash")
local shallows=anchor(root.Lagoon,"Tidal shallows")
local breakers=anchor(root.Beaches,"Lapping water")
local pearl=rgb(204,220,204)
local white=rgb(243,236,209)
local function node(parent,p,axis,across)
	local a=Instance.new("Attachment")
	a.CFrame=CFrame.fromMatrix(p,axis,across)
	a.Parent=parent
	return a
end
local function line(parent,a,b,w,color,alpha,bow,textured,speed)
	local diff=b-a
	if diff.Magnitude<.22 then return end
	local d=diff.Unit
	local n=d:Cross(Vector3.yAxis)
	local edge=Instance.new("Beam")
	edge.Name="Spindrift"
	edge.Attachment0=node(parent,a,(d+n*bow).Unit,(n-d*bow).Unit)
	edge.Attachment1=node(parent,b,(d-n*bow).Unit,(n+d*bow).Unit)
	edge.CurveSize0=diff.Magnitude*.34
	edge.CurveSize1=edge.CurveSize0
	edge.Width0=w
	edge.Width1=w*rnd(.57,1.18)
	edge.Color=ColorSequence.new(color)
	edge.LightInfluence=.34
	edge.LightEmission=.03
	edge.Segments=6
	edge.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,.99),NumberSequenceKeypoint.new(.22,alpha),
		NumberSequenceKeypoint.new(.68,math.min(.99,alpha+.05)),NumberSequenceKeypoint.new(1,.99)})
	if textured then
		edge.Texture="rbxasset://textures/particles/smoke_main.dds"
		edge.TextureLength=math.max(w*1.33,3)
		edge.TextureSpeed=speed or .16
	end
	if w>10 then
		edge.TextureMode=Enum.TextureMode.Stretch
		edge.TextureLength=1
		edge.TextureSpeed=0
	end
	edge.Parent=parent
end
local step=4
local grid={}
for x=-248,248,step do
	grid[x]={}
	for z=-228,228,step do grid[x][z]=wet(x,z) end
end
for x=-248,244,step do
	for z=-228,224,step do
		local c={grid[x][z],grid[x+step][z],grid[x+step][z+step],grid[x][z+step]}
		if c[1]==c[2] and c[2]==c[3] and c[3]==c[4] then continue end
		local corners={V(x,.16,z),V(x+step,.16,z),V(x+step,.16,z+step),V(x,.16,z+step)}
		local edges={}
		local outward=Vector3.zero
		for i=1,4 do
			local j=i%4+1
			if c[i]~=c[j] then
				local a,b=corners[i],corners[j]
				if c[i] then a,b=b,a end
				outward+=b-a
				for k=1,3 do
					local p=(a+b)*.5
					if wet(p.X,p.Z) then b=p else a=p end
				end
				table.insert(edges,b)
			end
		end
		if #edges~=2 or outward.Magnitude<1 then continue end
		local n=outward.Unit
		local a,b=edges[1],edges[2]
		local beach=z<30 and x>=-136 and x<54 and z> -80
		local parent=beach and breakers or surf
		local mid=(a+b)/2
		local d=b-a
		local t=rnd(.55,1.55)
		local p=a+n*t-d*.47
		local q=b+n*(t+rnd(-.4,.4))+d*.47
		local scale=beach and .84 or 1.3
		line(parent,p,q,rnd(.27,.72)*scale,beach and white or pearl,rnd(.28,.62),rnd(-.82,.82))
		line(parent,p-d*.45,q+d*.45,rnd(3,6)*scale,pearl,rnd(.31,.62),.04,true,beach and .095 or .26)
		if rnd(0,1)<.79 then
			local s=n*rnd(1.1,3.9)
			line(parent,p+s,q+s*.7,rnd(.13,.47),pearl,rnd(.43,.77),rnd(-1,1))
		end
		if beach then
			for j=1,3 do
				local offset=n*j*6
				local tint=({rgb(214,192,149),rgb(111,168,138),rgb(58,142,124)})[j]
				line(shallows,mid+offset-d*3.2,mid+offset+d*3.2,20,tint,.62+j*.065,.01,true,.03)
			end
		end
	end
end
-- Low broken swells parallel to the beach and through the entrance.
local function wave(x,z,angle,radius,length,fade)
	local a=V(x,.155,z)
	for j=1,length do
		local dir=angle+j/radius+math.noise(j/3,z)*.16
		local b=a+V(math.cos(dir),0,math.sin(dir))*rnd(3.8,8)
		if rnd(0,1)<.84 and wet(a.X,a.Z) and wet(b.X,b.Z) then
			line(shallows,a-(b-a)*.25,b+(b-a)*.25,rnd(.18,.56),pearl,rnd(fade,.89),rnd(-.44,.44))
			line(shallows,a,b,2.7,pearl,.71,.2,true,.12)
		end
		a=b
	end
end
wave(-112,24,-1.04,22,26,.36)
wave(-74,-26,-.56,17,16,.46)
wave(-61,74,-.48,21,19,.63)
wave(-81,147,-.46,24,25,.59)
wave(-103,190,-.54,26,32,.71)
wave(-226,144,.55,-28,14,.57)
wave(173,213,-.34,-24,18,.63)
wave(-224,-18,-1.1,29,20,.62)
return {#surf:GetChildren(),#shallows:GetChildren(),#breakers:GetChildren()}
