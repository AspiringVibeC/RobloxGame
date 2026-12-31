local T=workspace.Terrain
T:Clear()
T:SetMaterialColor(M.Grass,rgb(102,100,55))
T:SetMaterialColor(M.LeafyGrass,rgb(86,88,49))
T:SetMaterialColor(M.Ground,rgb(134,110,81))
T:SetMaterialColor(M.Mud,rgb(105,88,65))
T:SetMaterialColor(M.Rock,rgb(84,77,68))
T:SetMaterialColor(M.Slate,rgb(72,69,67))
T:SetMaterialColor(M.Sand,rgb(204,175,135))
T:SetMaterialColor(M.Sandstone,rgb(157,128,94))
T.WaterColor=rgb(14,67,65)
T.WaterWaveSize=.18
T.WaterWaveSpeed=7
T.WaterReflectance=.32
T.WaterTransparency=.64
T:FillBlock(cf(0,-36,0),V(3072,72,3072),M.Water)
-- Starting at the left spit, trace the bay clockwise and return along the outside.
local shore={{-111,162},{-124,134},{-132,101},{-136,71},{-140,49},{-132,23},{-122,5},{-102,-19},{-72,-43},{-39,-58},{-6,-68},{13,-68},{32,-60},{52,-45},{65,-32},{90,-12},{111,10},{125,37},{135,68},{133,89},{121,117},{95,144},{73,175},{69,194},{83,202},{115,200},{148,181},{162,156},{193,134},{213,98},{207,63},{199,39},{206,4},{215,-23},{200,-55},{180,-76},{169,-111},{176,-140},{160,-169},{128,-189},{91,-183},{58,-170},{35,-156},{0,-159},{-36,-172},{-68,-189},{-107,-197},{-135,-182},{-158,-142},{-181,-120},{-187,-89},{-196,-55},{-192,-37},{-206,-12},{-218,26},{-210,53},{-204,87},{-190,113},{-162,131},{-137,155}}
local routes={
	{{-135,58},{-141,17},{-124,-19},{-94,-49},{-66,-64},{-45,-69},{-25,-77},{-9,-94},{8,-100},{32,-94},{57,-90},{77,-76},{97,-61},{116,-43},{126,-22},{133,6},{131,31},{147,55},{161,84},{151,119},{121,151},{100,177}},
	{{-52,-74},{-43,-83}},{{-12,-93},{10,-109},{29,-119},{47,-111},{59,-112},{73,-106},{90,-76}},
	{{28,-119},{22,-135},{12,-154}},{{-48,-76},{-69,-103},{-82,-112},{-103,-114},{-133,-99},{-145,-71},{-151,-43},{-144,-22},{-131,-9}},
	{{9,-69},{25,-77},{45,-91},{51,-110}},{{45,-88},{51,-69},{56,-55},{64,-42}},
	{{109,-46},{118,-22},{113,4},{121,8},{133,6}},{{116,-45},{136,-37},{148,-30}},
	{{134,7},{149,1},{164,-16},{181,-46}},{{-68,-61},{-67,-40}},{{102,-67},{125,-81},{147,-94}},
}
local pads={{-36,-91,9,21},{2,-122,12,13},{60,-128,14,17},{103,-88,11,20},{155,-44,10,15},{146,28,9,16},{91,-32,5,19}}
local function dist(x,z,a,b)
	local dx,dz=b[1]-a[1],b[2]-a[2]
	local u=math.clamp(((x-a[1])*dx+(z-a[2])*dz)/(dx*dx+dz*dz),0,1)
	return ((x-a[1]-u*dx)^2+(z-a[2]-u*dz)^2)^.5
end
local function map(x,z)
	local inside,d,segment=false,1000,1
	for i,a in shore do
		local b=shore[i%#shore+1]
		if (a[2]>z)~=(b[2]>z) and x<(b[1]-a[1])*(z-a[2])/(b[2]-a[2])+a[1] then inside=not inside end
		local dd=dist(x,z,a,b)
		if dd<d then d,segment=dd,i end
	end
	local n=math.noise(x/28,z/28,3.7)
	local q=math.noise(x/8,z/8,7.4)
	local beach=segment>=5 and segment<=13
	local inner=segment<=22
	d=(inside and d or -d)+n*(beach and 3 or 8)+q*2.6
	if d<0 then
		local depth=math.min(47,-d*(beach and (.22+math.min(.33,-d*.005)) or inner and .67 or 1.23))
		return -depth,beach and depth<12 and M.Sand or depth<18 and M.Sandstone or M.Slate
	end
	local path=100
	for _,list in routes do
		for i=2,#list do path=math.min(path,dist(x,z,list[i-1],list[i])) end
	end
	local function rise(a,b,w,h,t) return t*math.exp(-((x-a)/w)^2-((z-b)/h)^2) end
	local ridge=rise(-110,-153,53,37,48)+rise(-154,-85,31,54,24)+rise(-183,16,23,60,20)
		+rise(-162,91,25,34,17)+rise(133,-146,40,31,37)+rise(177,-10,23,65,19)
		+rise(176,108,32,41,21)+rise(118,171,31,20,14)+rise(-28,-151,42,24,9)
	local slope=beach and .31 or inner and .65 or 1.65
	local h=math.min(d*slope,9+math.max(0,-z-65)*.053)
	h+=(ridge+3*n+q*1.35+ridge*.36*n)*math.clamp(d/19,0,1)
	if path<9 then h-=q*math.clamp(1-path/10,0,1) end
	for _,p in pads do
		local range=math.sqrt((p[1]-x)^2+(p[2]-z)^2)
		local t=math.clamp((range-p[4])/12,0,1)
		if d>1 then h+=(p[3]-h)*(1-t)*math.min(1,d/7) end
	end
	if x>46 and x<117 and z> -60 and z<10 then
		local line=z+44-(x-57)*.86
		local blend=math.clamp((14-math.abs(line))/9,0,1)
		h+=(math.min(4.75,d*.75)-h)*blend
	end
	local mat=(n+.35*q>.26) and M.LeafyGrass or M.Grass
	if ridge>17 and (n<.12 or d<14) or (not inner and d<6) or (inner and not beach and d<4) then mat=M.Rock end
	if beach and d<24+n*9+q*5 then mat=M.Sand end
	if path<5.6+q*2+n and d>4 and mat~=M.Sand then mat=M.Ground end
	return h-2*math.clamp(h/4,0,1),mat
end
local mats,occ={},{}
for i=1,128 do
	mats[i]={} occ[i]={}
	for j=1,40 do mats[i][j]={} occ[i][j]={} end
	for k=1,128 do
		local height,top=map(-258+i*4,-258+k*4)
		for j=1,40 do
			local base=-64+(j-1)*4
			local fill=math.clamp((height-base)/4,0,1)
			local mat=base<height-10 and M.Slate or top
			if base<0 and fill<.5 then mat=M.Water fill=1
			elseif fill==0 then mat=M.Air end
			mats[i][j][k]=mat occ[i][j][k]=fill
		end
	end
end
T:WriteVoxels(Region3.new(V(-256,-64,-256),V(256,96,256)),4,mats,occ)
root.Terrain:SetAttribute("Surface","Workspace.Terrain")
root.Lagoon:SetAttribute("SeaLevel",0)
root.Paths:SetAttribute("Material","Ground")
root.Ocean:SetAttribute("Span",3072)
