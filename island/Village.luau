-- Edit-time village pass. The finished houses are ordinary anchored geometry.
local rng=Random.new(7419)
local function rand(a,b) return rng:NextNumber(a,b) end
local pi=math.pi
local function pick(t) return t[rng:NextInteger(1,#t)] end
local function shade(c,n)
	return rgb(math.clamp(c.R*255+n,0,255),math.clamp(c.G*255+n,0,255),math.clamp(c.B*255+n,0,255))
end
local timber,heart,stain,flax,iron=rgb(84,62,44),rgb(109,83,57),rgb(49,40,32),rgb(153,127,89),rgb(54,54,49)
local siding={rgb(99,78,59),rgb(94,77,60),rgb(85,66,50),rgb(96,79,64),rgb(109,84,61),rgb(86,70,55)}
local shingle={rgb(129,106,78),rgb(119,104,86),rgb(140,115,85),rgb(107,93,76),rgb(133,119,98),rgb(117,100,81)}
local function board(parent,name,base,x,y,z,w,h,d,color,solid,mat)
	return part(parent,name,base*cf(x,y,z),V(w,h,d),color,mat or M.Wood,solid or false)
end
local function log(parent,name,base,a,b,d,color,mat)
	return beam(parent,name,base*a,base*b,d,color,mat or M.Wood,false)
end
local function cask(parent,base)
	local m=model(parent,"Tarred oak cask")
	local r=rand(.94,1.32)
	local function drum(y,h,radius,col,mat)
		part(m,"Cask",base*cf(0,y,0)*rot(0,0,pi/2),V(h,radius*2,radius*2),col,mat or M.Wood,false,Enum.PartType.Cylinder)
	end
	drum(1.55,3.1,r*.92,shade(heart,rand(-14,2)))
	drum(1.55,1.77,r,timber)
	for _,y in {.26,.72,2.38,2.84} do drum(y,.15,r*((y<.5 or y>2.65) and .96 or 1.03),iron,M.CorrodedMetal) end
	drum(3.12,.08,r*.84,heart)
	board(m,"Lid brace",base,0,3.19,0,1.59*r,.1,.24,timber)
end
local function crate(parent,base,k)
	local m=model(parent,"Slatted crate")
	local r=k*.5
	board(m,"Box",base,0,r,0,k,k,k,shade(timber,rand(-8,8)),false,M.WoodPlanks)
	for _,x in {-1,1} do
		for _,z in {-1,1} do board(m,"Stile",base,x*(r-.06),r,z*(r-.06),.32,k+.1,.32,heart) end
		for _,y in {.12,k-.12} do
			board(m,"Batten",base,0,y,r*x,k,.31,.19,heart)
			board(m,"Batten",base,r*x,y,0,.19,.31,k,heart)
		end
	end
	board(m,"Diagonal",base*cf(0,r,r+.09)*rot(0,0,.785),0,0,0,k*1.2,.29,.14,shade(heart,11))
end
local function coil(parent,f)
	local last=V(.3,0,0)
	for i=1,23 do
		local a,r=i*pi*.21,.30+i*.033
		local p=V(math.cos(a)*r,.04+math.sin(i*.11)*.05,math.sin(a)*r)
		log(parent,"Hemp",f,last,p,.165,flax,M.Fabric)
		last=p
	end
	log(parent,"Hemp",f,last,last+V(-.4,0,-1.4),.165,flax,M.Fabric)
end
local function lantern(parent,f)
	local m=model(parent,"Oil lantern")
	local brass=rgb(126,95,55)
	board(m,"Crane",f,0,1.46,-.4,.26,.25,1.52,timber)
	board(m,"Hook",f,0,.95,0,.1,.91,.1,iron,false,M.Metal)
	for _,s in {-1,1} do
		board(m,"Brass lid",f,0,.56*s,0,.96,.15,.93,brass,false,M.Metal)
		for _,z in {-1,1} do board(m,"Mullion",f,.34*s,0,.34*z,.09,1.05,.09,iron) end
	end
	local lens=board(m,"Amber lens",f,0,0,0,.71,1,.71,rgb(240,164,73),false,M.SmoothPlastic)
	local light=Instance.new("PointLight")
	light.Color=rgb(255,182,94)
	light.Brightness=1.55
	light.Range=11
	light.Parent=lens
end

-- Slack meshes follow the same droop as their head ropes.
local function seine(parent,f,w,h)
	local m=model(parent,"Drying seine")
	for _,s in {-1,1} do
		local x=s*w/2
		log(m,"Pole",f,V(x*.93,-2,0),V(x,h+.84,0),.43,heart)
		for _,y in {h-.2,h+.13} do log(m,"Lashing",f,V(x,y,0),V(x,y+.2,0),.55,flax,M.Fabric) end
		log(m,"Guy",f,V(x,-.15,3.1),V(x,h,0),.09,flax,M.Fabric)
	end
	local n=math.ceil(w/1.3)
	local function node(i,j)
		local u=i/n
		local sag=4*u*(1-u)
		local t=j/5
		return V((u-.5)*w*(1-.16*t),h*(1-.56*t)-h*sag*(.16+.21*t),t*.53+sag*t*.9)
	end
	for i=0,n do
		for j=0,5 do
			local p=node(i,j)
			if i>0 then log(m,"Fibre",f,node(i-1,j),p,(j==0 or j==5) and .135 or .065,flax,M.Fabric) end
		end
		-- The warp is a straight, clean strand between the two weighted edges.
		log(m,"Warp",f,node(i,0),node(i,5),i%2==0 and .09 or .06,flax,M.Fabric)
	end
end

local function roof(parent,base,w,d,top,rise,tint)
	local m=model(parent,"Split cedar roof")
	local run=w*.5+1.85
	local span=d+3.58
	local angle=math.atan2(rise,run)
	local length=math.sqrt(run*run+rise*rise)
	local ridge=base*cf(0,top+rise,0)
	-- Thin infill strips give each gable a triangular rake and weatherboard grain.
	for _,s in {-1,1} do
		for i=1,9 do
			local h=(i-.5)/9
			board(m,"Gable plank",base,0,top+rise*h,s*d/2,math.max(.3,2*run*(1-h)-.75),rise/9+.035,.38,pick(siding))
		end
		local f=ridge*rot(0,0,-s*angle)
		board(m,"Roof deck",f,s*length/2,0,0,length+.28,.53,span,stain,true)
		board(m,"Fascia",f,s*(length-.4),-.35,0,.54,.8,span+.31,timber)
		local count=math.floor(span/1.63+.5)
		local dz=span/count
		for col=1,count do
			local z=-span*.5+(col-.5)*dz
			local join=length*rand(.42,.64)
			local over=rand(-.08,.38)
			board(m,"Lower split",f,s*(join+length+over)/2,.35+rand(0,.08),z,length+over-join,.31,dz-.055,shade(pick(shingle),tint))
			board(m,"Upper split",f,s*(join+.35)/2,.53+rand(.01,.12),z,join+.35,.33,dz-.053,shade(pick(shingle),tint+rand(-7,7)))
			if col%3==1 then
				board(m,"Grain check",f,s*(length-.98),.617,z+rand(-.5,.5),1.98,.039,.052,stain)
			end
		end
		for _,endZ in {-span*.5,span*.5} do board(m,"Bargeboard",f,s*length/2,.04,endZ,length+.32,.95,.42,shade(timber,6)) end
		for j=-1,1 do
			local z=j*span*.304
			board(m,"Rafter tail",f,s*(length-.88),-.42,z,1.79,.51,.51,timber)
		end
	end
	board(m,"Ridge line",ridge,0,.55,0,1.18,.81,span+.92,shade(heart,17))
	for _,s in {-1,1} do
		board(m,"Ridge binding",ridge,0,.55,s*(span/2-.8),1.24,.9,.44,iron,false,M.Metal)
	end
end

local function canvas(parent,f,w,cloth)
	local m=model(parent,"Waxed canvas shade")
	local function point(x,t) return V(x,9.68-2.25*t-2.78*t*(1-t),t*8) end
	for _,s in {-1,1} do
		local x=s*(w/2-.28)
		log(m,"Stanchion",f,V(x,-2,7.86),V(x,8.2,7.86),.42,heart)
		log(m,"Tie",f,V(x,7.5,7.86),V(x,7.91,7.86),.55,flax,M.Fabric)
		log(m,"Stay",f,V(x,7.35,7.86),V(x,6.1,6.55),.24,timber)
	end
	log(m,"Spread",f,point(-w/2,1),point(w/2,1),.38,heart)
	for i=1,5 do
		local t0,t1=(i-1)/5,i/5
		local a,b=point(0,t0),point(0,t1)
		local strip=f*cf((a+b)/2)*rot(math.atan2(a.Y-b.Y,b.Z-a.Z),0,0)
		board(m,"Canvas",strip,0,0,0,w,.13,(a-b).Magnitude+.05,cloth,false,M.Fabric)
		for _,x in {-w/2,w/2} do log(m,"Hem",f,point(x,t0),point(x,t1),.157,shade(cloth,25),M.Fabric) end
	end
end

local function window(parent,f,w,lamp)
	local m=model(parent,"Shuttered light")
	board(m,"Recess",f,0,0,0,w+.6,4.2,.39,stain)
	board(m,"Bottle glass",f,0,0,.23,w-.38,3.38,.15,lamp and rgb(211,141,61) or rgb(57,59,54),false,M.SmoothPlastic)
	for _,x in {-w/2,0,w/2} do board(m,"Frame",f,x,0,.36,.28,4,.23,timber) end
	board(m,"Glazing bar",f,0,0,.4,w,.2,.21,timber)
	for _,s in {-1,1} do board(m,"Sill",f,0,s*1.99,.29,w+.86,.39,.59,heart) end
end

local function wall(parent,f,width,h,door,lit,panes)
	local function run(x,w)
		board(parent,"Wall core",f,x,h/2,0,w,h,.54,stain,true)
		local n=math.ceil(w/1.71)
		for i=1,n do
			local length=h+rand(-.16,.1)
			local c=pick(siding)
			local a=x-w/2+(i-.5)*w/n
			-- Rotate the grain with each vertical weatherboard.
			board(parent,"Weatherboard",f*cf(a,h/2,rand(.27,.38))*rot(0,0,pi/2),0,0,0,length,w/n-.045,.28,c)
		end
		for _,y in {.35,h-.3} do board(parent,"Ledger",f,x,y,.38,w,.65,.56,timber) end
	end
	if door then
		local clear=door=="open" and 7.5 or 4.8
		local wing=(width-clear)/2
		for _,s in {-1,1} do
			run(s*(wing+clear)/2,wing)
			board(parent,"Jamb",f,s*clear/2,h*.5,.25,.62,h,.85,heart,true)
			if panes==2 or s==-1 then window(parent,f*cf(s*(wing+clear)/2,5.4,.53),math.min(3.6,wing-2),lit and s==-1) end
		end
		board(parent,"Lintel",f,0,(h+7.6)/2,.02,clear,h-7.6,.85,timber,true)
		board(parent,"Head rail",f,0,7.8,.4,clear+.87,.56,.56,heart)
		if door~="open" then
			board(parent,"Door",f,0,3.77,.02,clear-.35,7.54,.5,stain,true)
			for i=-2,2 do board(parent,"Tongue and groove",f,i*.84,3.75,.29,.79,7.4,.23,shade(timber,rand(-18,1))) end
			for _,y in {1.21,6.4} do board(parent,"Lock rail",f,0,y,.45,4.26,.43,.2,heart) end
			board(parent,"Brace",f*cf(0,3.8,.48)*rot(0,0,.94),0,0,0,5.74,.45,.22,heart)
			board(parent,"Latch",f,-1.65,3.72,.62,.65,.3,.32,iron,false,M.Metal)
		else
			local leaf=f*cf(clear*.5,3.78,.44)*rot(0,1.32,0)
			board(parent,"Open door",leaf,1.72,0,0,3.44,7.52,.39,timber,false,M.WoodPlanks)
			for _,y in {-2.63,2.63} do board(parent,"Lock rail",leaf,1.72,y,.22,3.42,.38,.21,heart) end
		end
	else
		run(0,width)
		if panes>0 then window(parent,f*cf(0,5,.52),3.54,lit) end
	end
end

-- x, z, platform, front X/Z, width, depth, roof shape, open door, awning, roof patina
local houses={
	{"West fishers",-36,-91,9,-.6,.8,23,28,true,false,2,-4},
	{"Net shed",2,-122,12,.4,.92,16,13,false,true,0,-26},
	{"Hill cottage",60,-128,14,-.4,.92,24,17,false,false,0,5},
	{"Upper loft",103,-88,11,-.62,.78,28,20,false,true,1,7},
	{"East cottage",155,-44,10,-.6,.8,18,19,true,false,0,1},
	{"South cottage",146,28,9,-.6,.8,24,18,false,false,1,-5},
	{"Quay house",91,-32,5,-.65,.76,29,20,false,false,2,-1}
}
for i,data in houses do
	local name,x,z,y,fx,fz,w,d,gable,open,awning,tint=table.unpack(data)
	local m=model(root.Village,name)
	local base=cf(x,y,z)*rot(0,math.atan2(fx,fz),0)
	local floor=base*cf(0,2.08,0)
	local front=floor*cf(0,0,d*.5)
	local flank=floor*cf(w/2,0,0)*rot(0,pi/2,0)
	local h=(i==2 and 8.6 or i==7 and 10.9 or i==1 and 10.46 or 9.55)
	local rise=math.min(8.3,(gable and w or d)*.35)
	local frame=model(m,"Post and beam")
	board(frame,"Joists",floor,0,-.78,0,w+1,1.2,d+1,timber,true)
	board(frame,"Floor",floor,0,-.18,0,w+.55,.36,d+.69,heart,true,M.WoodPlanks)
	for _,s in {-1,1} do
		for _,t in {-1,1} do
			board(frame,"Corner post",floor,w/2*s,h/2,d/2*t,.97,h+.72,.97,timber,true)
			board(frame,"Footing",floor,w/2*s,-3.1,d/2*t,1.35,6.2,1.35,stain,true)
		end
		board(frame,"Footing",floor,0,-3.1,d/2*s,1.12,6.2,1.12,stain,true)
		board(frame,"Footing",floor,w/2*s,-3.1,0,1.12,6.2,1.12,stain,true)
	end
	for step=0,3 do
		local depth=step==0 and 2.35 or 1.18
		local pos=step==0 and 1.05 or 1.6+step*1.18
		local level=-.52*step
		board(frame,"Tread",front,0,level-.22,pos,6.25,.45,depth,shade(heart,rand(-9,5)),true,M.WoodPlanks)
		for _,s in {-1,1} do board(frame,"Support",front,2.55*s,level-1.39,pos,.56,2.32,.69,timber,true) end
	end
	wall(frame,front,w,h,open and "open" or "closed",i==3 or i==7 or i==1,i==7 and 2 or 1)
	wall(frame,flank,d,h,nil,i==5 or i==1,1)
	wall(frame,floor*cf(-w/2,0,0)*rot(0,-pi/2,0),d,h,nil,false,1)
	wall(frame,floor*cf(0,0,-d/2)*rot(0,pi,0),w,h,nil,false,0)
	if gable then roof(m,floor,w,d,h,rise,tint)
	else roof(m,floor*rot(0,pi/2,0),d,w,h,rise,tint) end
	lantern(m,front*cf(open and 4.43 or 3.21,6,1.33))
	local supplies=model(m,"Supplies")
	if awning==2 then
		local canopy=base*cf(w/2,0,0)*rot(0,pi/2,0)
		if i==1 then
			for _,s in {-1,1} do canvas(m,canopy*cf(s*6.5,0,0),12.2,rgb(122,75,52)) end
		else canvas(m,canopy,17,rgb(115,73,49)) end
		crate(supplies,canopy*cf(-4,0,4.2)*rot(0,.24,0),3.4)
		cask(supplies,canopy*cf(4,0,3.8))
		cask(supplies,canopy*cf(1.44,0,3.35))
	elseif awning==1 then
		local canopy=front*cf(0,-2.08,.6)
		canvas(m,canopy,11,i==6 and rgb(119,81,53) or rgb(137,90,61))
	end
	local foot=front*cf(0,-2.08,0)
	local pile=foot*cf(-w/2+1.45,0,2.65)*rot(0,rand(-.42,.12),0)
	crate(supplies,pile,3.12)
	if i%2==1 then
		coil(supplies,pile*cf(0,3.24,0))
	else
		crate(supplies,pile*cf(.1,3.17,.1)*rot(0,.24,0),2.4)
	end
	cask(supplies,foot*cf(w/2-1.36,0,2.16))
	if w>21 then cask(supplies,foot*cf(w/2-4.26,0,2.38)) end
	if open then
		local back=floor*cf(0,.02,-d/2+2)
		crate(supplies,back*cf(2,0,0),3.1)
		cask(supplies,back*cf(-2,0,0))
		cask(supplies,back*cf(-4.5,0,.23))
	end
end

for _,spec in {{-69,-81,-.23,14,11},{11,-107,-.1,13,12},{132,-65,-.71,14,12},{-89,-72,-.83,9,8},{76,-109,-.57,8,7}} do
	local x,z,angle,w,h=table.unpack(spec)
	local y=ground(x,z)
	if y>0 then
		local f=cf(x,y,z)*rot(0,angle,0)
		seine(root.Props,f,w,h)
	end
end
