-- Static scenery pass. Coordinates follow individual trees in the concept.
local rng=Random.new(8193)
local function rand(lo,hi) return rng:NextNumber(lo,hi) end
local up=Vector3.yAxis
local tau=2*math.pi
local function radial(a) return V(math.cos(a),0,math.sin(a)) end
local function tint(col,scale)
	return Color3.new(col.R*scale,col.G*scale,col.B*scale)
end
local peat=rgb(81,68,49)
local ochre=rgb(155,137,72)
local olives={rgb(95,99,48),rgb(115,117,53),rgb(77,86,46),rgb(99,106,58),rgb(133,126,63)}
local function leafTone() return tint(olives[rng:NextInteger(1,#olives)],1.12) end

-- Conform low vegetation to the stone shelves as well as the grassy slopes.
local cliffs=RaycastParams.new()
cliffs.FilterType=Enum.RaycastFilterType.Include
cliffs.FilterDescendantsInstances={root.Cliffs}
local function foot(x,z)
	local y=ground(x,z)
	local hit=workspace:Raycast(V(x,180,z),V(0,-250,0),cliffs)
	if hit and hit.Position.Y>y then return hit.Position end
	return V(x,y,z)
end

-- A wedge has a short edge at local -Z. Its broad end is tucked into the stem.
local function leaf(m,a,b,axis,width,depth,col)
	local dir=(a-b).Unit
	local right=axis:Cross(dir).Unit
	local frame=CFrame.fromMatrix((a+b)/2,right,dir:Cross(right),dir)
	part(m,"Leaf",frame,V(depth,width,(a-b).Magnitude),col,M.LeafyGrass,false,Enum.PartType.Wedge)
end

local function palm(name,x,z,height,size,dx,dz)
	local palm=model(root.Vegetation,name)
	local base=foot(x,z)
	assert(base.Y>0,"Palm base offshore: "..name)
	local lean=V(dx,0,dz)
	local prev=base-up*2
	for k=1,11 do
		local t=k/11
		local p=base+up*(height*t)+lean*(t*(2-t)) + V(-dz,0,dx)*(.16*math.sin(t*math.pi))
		local d=(2.3-.94*t+.45*math.exp(-7*t))*size
		local along=(p-prev).Unit
		beam(palm,"Ringed trunk",prev-along*.15,p+along*.12,d,tint(peat,rand(1.07,1.3)),M.Wood,true)
		beam(palm,"Old leaf scar",p-along*.18,p+along*.07,d+.1,peat,M.Wood)
		prev=p
	end
	local crown=prev
	for i=1,5 do
		local reach=radial(i*tau/5)*size
		beam(palm,"Buttress",base+up*2.1,base+reach*1.96-up*1.1,.71*size,peat,M.Wood)
		beam(palm,"Crown sheath",crown-up*2.1,crown+reach*.9+up*.55,.92*size,rgb(98,88,49),M.Wood)
	end
	local angle=rand(0,tau)
	for i=1,10 do
		local young=i>7
		local dir=radial(angle+(young and (i-7)*tau/3+.36 or i*tau/7)+rand(-.13,.13))
		local side=dir:Cross(up)
		local length=size*1.19*(young and rand(8,11.5) or rand(12,15))
		local rise=young and rand(1.24,1.58) or rand(.57,.95)
		local bend=rise+(young and rand(-.52,-.28) or rand(.18,.55))
		local wind=rand(-.13,.13)
		local function point(t)
			return crown+length*(dir*t+up*(t*(rise-t*bend))+side*(t*t*wind))
		end
		local col=tint(leafTone(),young and 1.21 or .95)
		-- Folded leaflets descend in offset pairs from a gently bowed rib.
		for j=1,4 do
			beam(palm,"Midrib",point((j-1)/4),point(j/4),size*(.34-.05*j),tint(col,1.05),M.Wood)
		end
		for j=1,8 do
			for _,sign in {-1,1} do
				local t=j*.112+sign*.013
				local a=point(t)-up*(length*bend*.009)
				local along=(point(t+.03)-point(t)).Unit
				local span=size*(.47+1.66*math.sin(t*math.pi))*rand(.87,1.16)
				local tip=a+side*span*sign+along*(1.5*size+t)-up*span*rand(.49,.92)
				leaf(palm,a,tip,along,length*rand(.21,.265),.115*size,tint(col,rand(.87,1.13)))
			end
		end
	end
end

-- The gaps between the groups frame the village. Keep the water side open.
palm("West beach palm",-141,-46,26,1.08,4,-1)
palm("Windward palm",-107,-69,23,.91,5,1)
palm("Summit palm",-75,-128,21,.84,3,-2)
palm("West grove palm",-62,-117,25,.93,1,-2)
palm("Net shed palm",-10,-108,24,.74,2,0)
palm("High saddle palm",49,-154,26,1.09,3,-2)
palm("East grove palm",117,-116,23,.92,-5,-1)
palm("Lookout palm",137,-110,22,1.01,-4,1)
palm("Headland palm",150,78,20,.87,4,1)

local scrub=model(root.Vegetation,"Sea grape thickets")
local herbs=model(root.Vegetation,"Beach grasses and wild ginger")
local vines=model(root.Vegetation,"Rock creepers")
local function tuft(a,r,grass)
	local spin=rand(0,tau)
	local color=grass and rgb(142,136,78) or leafTone()
	for n=1,(grass and 4 or 6) do
		local v=radial(spin+n*2.4)
		local width=(grass and .13 or .39)*r
		local b=a+(v*rand(.46,1.25)+up*rand(.42,1.28))*r
		leaf(herbs,a,b,v:Cross(up),width,.074*r,tint(color,rand(.8,1.11)))
	end
end
local function shrub(x,z,h)
	local a=foot(x,z)
	if a.Y<2 then return end
	local soil=workspace:Raycast(a+up*3,-up*6,params)
	if soil and soil.Material==M.Ground then return end
	local tone=leafTone()
	local spin=rand(0,tau)
	for n=1,5 do
		local v=radial(spin+n*2.4)
		local p=a+v*(n==1 and 0 or h*rand(.35,.85))
		p=foot(p.X,p.Z)
		if p.Y>1 and math.abs(p.Y-a.Y)<h then
			local radius=h*(n==1 and 1 or rand(.53,.84))
			local col=tint(tone,n==1 and .96 or rand(.68,1.12))
			local c=p+up*radius*.25
			local patch=part(scrub,"Foliage",cf(c)*rot(rand(-.38,.38),n*2.4,rand(-.28,.28)),V(1.9,1.65,2.4)*radius,col,M.LeafyGrass)
			local mesh=Instance.new("SpecialMesh")
			mesh.MeshType=Enum.MeshType.Sphere
			mesh.Parent=patch
			for j=-1,1,2 do
				local axis=radial(spin+n*2.4+j*.53)
				leaf(scrub,c+up*radius*.49,c+(axis*1.34+up*rand(.37,.99))*radius,axis:Cross(up),radius*.57,.11,tint(col,rand(.93,1.2)))
			end
		end
	end
	for j=1,2 do
		local p=a+radial(spin+j*2.21)*h*rand(1.42,2.1)
		p=foot(p.X,p.Z)
		if p.Y>1 then tuft(p-up*.22,math.clamp(h*rand(.38,.81),1.2,3.8),j==1) end
	end
end

-- Bands of scrub follow the inner feet of the cliffs. The middle of the
-- crescent is intentionally empty except for isolated driftwood.
for _,v in {
	{-138,124,3},{-161,101,4},{-171,74,5},{-177,50,4},{-174,22,4},{-156,-5,5},
	{-156,-35,6},{-133,-41,3},{-121,-58,6},{-119,-77,5},{-95,-89,5},
	{-108,-100,7},{-87,-116,6},{-74,-129,5},{-58,-135,7},{-53,-148,6},
	{-32,-150,6},{-24,-137,4},{-12,-149,5},{8,-150,5},{34,-154,7},
	{52,-162,5},{68,-152,6},{87,-132,5},{96,-139,5},{119,-119,7},
	{135,-115,5},{143,-95,6},{159,-73,5},{173,-64,5},{189,-39,5},
	{180,-23,6},{168,-4,5},{164,8,4},{172,38,5},{172,55,7},{149,65,4},
	{161,81,4},{155,112,6},{142,132,5},{122,153,3},
	{28,-103,4},{36,-104,6},{42,-103,4},{69,-67,3.5},{123,-48,3},{136,-5,3},
} do
	shrub(v[1],v[2],v[3])
end

-- Runners trace the actual incline rather than floating above a ledge.
for _,v in {{-157,-31},{-119,-77},{-89,-119},{-60,-139},{-28,-149},{67,-154},{119,-120},{167,-4},{165,55},{156,110},{-174,44}} do
	local p=foot(v[1],v[2])
	if p.Y<3 then continue end
	local n=V(-p.X,0,-p.Z).Unit
	for j=1,8 do
		local nextPoint=p+n*1.45+n:Cross(up)*math.sin(j*1.3)*.43
		local b=foot(nextPoint.X,nextPoint.Z)
		if b.Y<1 or math.abs(b.Y-p.Y)>2.5 then break end
		beam(vines,"Runner",p+up*.15,b+up*.15,.15,rgb(72,79,40),M.Grass)
		local d=n:Cross(up)*(-1)^j
		leaf(vines,p+up*.16,p+n*.73+d*1.05+up*.58,n,.73,.1,leafTone())
		p=b
	end
end

for _,v in {{-106,-40},{-83,-53},{-61,-69},{-28,-71},{8,-79},{53,-70},{128,22},{150,59}} do
	local a=foot(v[1],v[2])
	if a.Y>1 then
		tuft(a-up*.15,2.4,false)
		for k=1,3 do
			local b=a+radial(k*2.4)*.42+up*rand(1.24,1.99)
			beam(herbs,"Stem",a,b,.065,peat,M.Grass)
			part(herbs,"Small bloom",cf(b),V(.32,.32,.32),k==1 and ochre or rgb(197,178,131),M.Fabric,false,Enum.PartType.Ball)
		end
	end
end

local drift=model(root.Props,"Strandline driftwood")
for _,v in {{-73,-54,-.56,14},{-69,-55,-.4,8},{-107,-18,-.82,7},{-114,-13,-.24,3.8},{-83,-50,.11,3.2},{8,-72,.41,5.6}} do
	local x,z,angle,length=table.unpack(v)
	local d=radial(angle)
	local function onSand(t)
		local p=V(x,0,z)+d*t*length
		return V(p.X,ground(p.X,p.Z)+length*.019,p.Z)
	end
	local a,b,c=onSand(-.5),onSand(.14),onSand(.5)
	if math.min(a.Y,b.Y,c.Y)<.1 then continue end
	local bark=tint(rgb(126,104,79),rand(.79,1.2))
	local width=length*.061
	beam(drift,"Salt bleached trunk",a,b,width,bark,M.Wood)
	beam(drift,"Broken end",b-d*.18,c+up*.17,width*.75,tint(bark,1.11),M.Wood)
	beam(drift,"Fork",b,b+(d+d:Cross(up)+up*.7)*length*.14,width*.44,bark,M.Wood)
	beam(drift,"Twig",a:Lerp(b,.2),a+up*length*.11,width*.28,peat,M.Wood)
end
for _,v in {{-142,-59},{-117,-96},{-75,-141},{-34,-151},{31,-158},{92,-134},{140,-100},{170,-46},{182,14},{155,102},{-161,91},{-170,13}} do
 for j=1,5 do
  shrub(v[1]+rand(-14,14),v[2]+rand(-10,10),rand(2.4,5.2))
 end
end
local tracks=model(root.Beaches,"Weathered tracks")
for i=0,14 do
 local x=-63+1.54*i
 local z=-56-i*.59+(i%2-.5)*.75
 local h=ground(x,z)
 if h>.55 then
  local p=part(tracks,"Disturbed sand",cf(x,h-.04,z)*rot(0,.42+rand(-.16,.16),0),V(1.04,.16,.48),rgb(146,122,92),M.Sand,false,Enum.PartType.Ball)
  p.Transparency=rand(.39,.73)
  p.CastShadow=false
 end
end
