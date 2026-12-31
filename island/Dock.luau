-- Edit-mode scenery only. Local frames use +X along the wharf and +Z out to sea.
local rng=Random.new(28019)
local function jitter(r) return rng:NextNumber(-r,r) end
local oak, tar, iron = rgb(108,80,57),rgb(55,43,34),rgb(52,48,42)
local rail,hemp,rope=rgb(160,126,86),rgb(152,127,88),rgb(106,86,61)
local timber=M.Wood
local Y=Vector3.yAxis
local function board(parent,label,f,s,tint,solid)
	return part(parent,label,f,s,tint,timber,solid)
end
local function plank(parent,label,a,b,w,h,c,solid)
	local f=CFrame.lookAt((a+b)/2,b)*rot(0,math.pi/2,0)
	return board(parent,label,f,V((b-a).Magnitude+.08,h,w),c,solid)
end
local function line(parent,a,b,sag,diam)
	local n=math.max(5,math.ceil((b-a).Magnitude/2.6))
	local prev=a
	for i=1,n do
		local t=i/n
		local p=a:Lerp(b,t)-Y*(4*t*(1-t)*sag)
		beam(parent,"Laid hemp",prev,p,diam,hemp,M.Fabric)
		prev=p
	end
end
local function coil(parent,f,scale)
	local prev
	for i=0,32 do
		local angle=i*math.pi/5
		local r=scale*(.57+i*.048)
		local p=f*V(r*math.cos(angle),.11,.81*r*math.sin(angle))
		if prev then beam(parent,"Rope coil",prev,p,.18,hemp,M.Fabric) end
		prev=p
	end
end

local wharf=model(root.Dock,"Tide quay")
local pier=model(root.Dock,"South pier")
local w=cf(57,5,-44)*rot(0,-math.atan2(50,58),0)
local p=cf(103,5,15)*rot(0,-math.atan2(22,63),0)
local length=math.sqrt(63^2+22^2)
local function weathered()
	return rgb(144,111,79):Lerp(rgb(88,70,56),rng:NextNumber(.08,.92))
end
local function piling(parent,point,top)
	local t=point+Y*top
	local bottom=math.min(-3,ground(point.X,point.Z)-1)
	beam(parent,"Salt worn pile",V(point.X,bottom,point.Z),t,1.53,oak,timber,true)
	beam(parent,"Tide stain",V(point.X,bottom,point.Z),V(point.X,.36+jitter(.18),point.Z),1.57,tar,timber)
	beam(parent,"Cut end",t,t+Y*.09,1.47,rail,timber)
	beam(parent,"Heartwood",t+Y*.09,t+Y*.12,.96,rgb(128,97,66),timber)
	for _,v in {.32,.51,.7} do
		beam(parent,"Lashing",t-Y*v,t-Y*(v+.16),1.71,v==.51 and rope or hemp,M.Fabric)
	end
	return t-Y*.62
end
-- Exposed scarf joints, cut planks and occasional inset fasteners.
local function deck(parent,f,startDepth,depth,x0,x1,n,split)
	for i=1,n do
		local width=depth/n
		local z=startDepth+(i-.5)*width
		local last=x0+jitter(.26)
		for j=1,split do
			local x=x0+(x1-x0)*j/split+jitter(j==split and .25 or 4)
			local h=jitter(.038)
			local center=f*cf((last+x)/2,h-.25,z)*rot(0,jitter(.0018),0)
			board(parent,"Quay plank",center,V(x-last-.045,.5,width-.047),weathered(),true)
			if i%3==0 and j==1 or (i%2==0 and j==split) then
				local endX=(j==1 and last+.65 or x-.65)
				local at=f*V(endX,h,z)
				beam(parent,"Square nail",at,at+.035*Y,.15,iron,M.Metal)
			end
			last=x
		end
	end
end
deck(wharf,w,-4,24,0,77,16,4)
for _,z in {-2.5,4,11,19.1} do
	board(wharf,"Scantling",w*cf(38,-1.23,z),V(78,1.54,1.32),tar,true)
end
for i=0,6 do
	local x=12.65*i+.5
	board(wharf,"Cross bearer",w*cf(x,-2.45,8),V(1.45,1.24,24),oak)
	piling(wharf,w*V(x,0,10),-.96)
end
local posts={}
for i=0,6 do
	local x=12.65*i+.5
	posts[i]=piling(wharf,w*V(x,0,20),2.55+jitter(.47))
	if i>0 then
		local a=posts[i-1]-Y*4.14
		local b=posts[i]-Y*4.14
		line(wharf,a,b,1.85,.2)
		plank(wharf,"Knee",w*V(x,-4.3,19.3),w*V(x-4,-1.64,19.3),.9,.72,oak)
	end
end
-- Keep the builder's slip ahead of the two skiffs open to the water.
for _,x in {12.65,38} do
	local f=w*cf(x,0,20)
	local m=model(root.Dock,"Tender landing")
	deck(m,f,0,7,-2.55,2.55,5,1)
	board(m,"Slip stringer",f*cf(0,-.96,3.5),V(4.94,1.12,7),tar,true)
	piling(m,f*V(-2.55,0,7),.7)
	piling(m,f*V(2.55,0,7),.7)
end
-- Overlap the quay apron by half a plank at the angled joint.
local extension=cf(0,.1,0)*p
deck(pier,extension,-5,length+5,-8.55,8.55,45,1)
for _,x in {-7.6,0,7.6} do
	board(pier,"Pier stringer",p*cf(x,-1.1,length*.5),V(1.22,1.58,length+2),tar,true)
end
for i=0,5 do
	local z=7+(length-7)*i/5
	board(pier,"Cross brace",p*cf(0,-2.34,z),V(18,1.24,1.2),oak)
	for _,s in {-1,1} do
		local x=s*8.5
		local t=piling(pier,p*V(x,0,z),2.34+jitter(.47))
		if i>0 then
			if s>0 and i<=3 then
				line(pier,t,p*V(x,1.67,z-(length-7)/5),1.15,.2)
			else
				line(pier,t-Y*4,p*V(x,-2.26,z-(length-7)/5),1.75,.24)
			end
		end
		plank(pier,"Knee",p*V(x,-4.47,z),p*V(x*.5,-1.76,z),.95,.71,oak)
	end
end
line(pier,p*V(-8.5,-2.3,length),p*V(8.5,-2.3,length),2.3,.26)
for _,x in {-1.67,1.67} do
	board(pier,"Boarding ladder",p*cf(x,-2.54,length+.78),V(.42,7.9,.54),oak,true)
end
for i=0,5 do
	board(pier,"Ladder rung",p*cf(0,-.2-1.12*i,length+.85),V(3.32,.32,.54),rail,true)
end

local function lamp(f)
	local m=model(root.Dock,"Oil lantern")
	board(m,"Oak gallows",f*cf(0,5.25,0),V(.77,10.7,.77),oak,true)
	board(m,"Crossarm",f*cf(1.69,10,0),V(5.29,.58,.64),rail)
	plank(m,"Knee",f*V(0,7.65,0),f*V(2.23,10,0),.47,.54,oak)
	for _,y in {1.77,2.02,8.8,9.05} do
		beam(m,"Serving",f*V(0,y,0),f*V(0,y+.23,0),1.15,hemp,M.Fabric)
	end
	beam(m,"Hanger",f*V(3.66,10,0),f*V(3.66,8.68,0),.13,iron,M.Metal)
	for _,y in {6.71,8.65} do
		board(m,"Cap",f*cf(3.66,y,0),V(1.55,.22,1.55),iron)
	end
	for _,x in {-1,1} do
		for _,z in {-1,1} do
			board(m,"Lantern stile",f*cf(3.66+x*.58,7.65,z*.58),V(.1,1.96,.1),iron)
		end
	end
	local glass=part(m,"Honey glass",f*cf(3.66,7.65,0),V(1.12,1.7,1.12),rgb(249,183,90),M.Glass)
	glass.Transparency=.12
	local glow=Instance.new("PointLight")
	glow.Brightness=1.8
	glow.Color=rgb(255,170,84)
	glow.Range=14
	glow.Shadows=true
	glow.Parent=glass
end
lamp(w*cf(.27,0,14.8))
lamp(w*cf(76,0,4)*rot(0,-math.pi/2,0))

local function keg(f)
	local m=model(root.Dock,"Herring cask")
	beam(m,"Staves",f.Position,f*V(0,3.66,0),2.82,oak,timber,true)
	beam(m,"Bilge",f*V(0,.65,0),f*V(0,2.98,0),3.07,rgb(111,83,59),timber)
	beam(m,"Lid",f*V(0,3.66,0),f*V(0,3.78,0),2.59,rail,timber)
	for _,y in {.16,.76,2.81,3.38} do
		beam(m,"Iron hoop",f*V(0,y,0),f*V(0,y+.19,0),(y==.16 or y==3.38) and 2.93 or 3.16,iron,M.Metal)
	end
	beam(m,"Bung",f*V(.71,3.75,0),f*V(.71,3.84,0),.45,tar,timber)
end
local function crate(f)
	local m=model(root.Dock,"Tackle crate")
	board(m,"Boarded chest",f*cf(0,1.7,0),V(4.1,3.34,3.2),tar,true)
	for i=1,5 do board(m,"Slatted lid",f*cf(0,3.45,(i-3)*.643),V(4.15,.19,.584),oak) end
	for i=1,4 do
		local face=f*rot(0,i*math.pi/2,0)
		local span=i%2==1 and 3.2 or 4.1
		face*=cf(0,0,(7.3-span)/2)
		for _,y in {.23,3.26} do board(m,"Frame",face*cf(0,y,0),V(span+.24,.4,.38),rail) end
		for _,s in {-1,1} do board(m,"Corner",face*cf(s*(span/2-.12),1.74,0),V(.4,2.8,.38),oak) end
		plank(m,"Brace",face*V(-span/2+.31,.46,.07),face*V(span/2-.31,3,.07),.23,.4,rail)
	end
end
crate(w*cf(4,0,11)*rot(0,.17,0))
crate(w*cf(8.3,0,12.1)*rot(0,-.04,0))
crate(w*cf(54,0,4.2)*rot(0,.18,0))
crate(w*cf(59,0,3)*rot(0,-.05,0))
keg(w*cf(2.5,0,6))
keg(w*cf(15,0,3))
keg(w*cf(19,0,4))
keg(w*cf(54,0,8))
keg(w*cf(67,0,2))
coil(wharf,w*cf(4,0,15.6),1.46)
coil(pier,p*cf(-5,.11,length-6),1.36)
coil(pier,p*cf(5.6,.11,23),.97)

-- The hull narrows and rises toward both stems; gunwale and keel follow
-- different profiles so the transverse ribs taper into the bilge.
local function skiff(name,x,z,yaw,len,width,post)
	local m=model(root.Boats,name)
	local f=cf(x,0,z)*rot(0,yaw,0)
	if not post then
		local beachY=math.max(0,ground(x,z)+.52)
		f=cf(0,beachY,0)*f*rot(.074,0,.065)
	end
	local function point(t,s,h)
		local half=.5*width*(1-math.abs(t)^2.32)*(.75+.25*h)+.14
		local y=-.75+2.55*h+(.36+.8*h)*t^4
		return f*V(s*half,y,len*.5*t)
	end
	local function sidePiece(a,b,s,h)
		local front,back=point(a,s,h),point(b,s,h)
		local tint=h<.45 and tar or oak
		plank(m,"Clinker strake",front,back,.53,1.09,tint,true)
	end
	for i=1,12 do
		local a,b=(i-7)/6,(i-6)/6
		local t=(a+b)/2
		for _,s in {-1,1} do
			for _,h in {.16,.5,.85} do sidePiece(a,b,s,h) end
			plank(m,"Sheer rail",point(a,s,1.04),point(b,s,1.04),.69,.3,rail,true)
			plank(m,"Rubbing strake",point(a,s,.63)+f.RightVector*s*.22,point(b,s,.63)+f.RightVector*s*.22,.33,.2,tar)
			if i<12 and i%2==1 then
				plank(m,"Rib",point(b,s,.06)-f.RightVector*s*.48,point(b,s,.98)-f.RightVector*s*.38,.46,.37,oak)
			end
		end
		local center=f*cf(0,.1+.36*t^4,len*.5*t)
		board(m,"Sole",center,V((point(t,1,.29)-point(t,-1,.29)).Magnitude,.42,len/12+.08),weathered(),true)
	end
	for _,t in {-1,1} do
		board(m,"Stem",f*cf(0,1.73,len*.5*t),V(.62,3.2,.63),tar)
		board(m,"Painter cleat",f*cf(0,3.3,len*.5*t),V(1.14,.18,.55),rail)
	end
	for _,t in {-.55,-.12,.34,.71} do
		local a,b=point(t,1,.8),point(t,-1,.8)
		plank(m,"Thwart",a,b,1.62,.42,rail,true)
		for _,s in {-1,1} do
			beam(m,"Peg",point(t,s,.86)-f.RightVector*s*.52,point(t,s,.91)-f.RightVector*s*.52,.17,iron,M.Metal)
		end
	end
	if post then
		line(m,f*V(0,3.29,-len*.5),post,2.51,.185)
	else
		local o=f*cf(1.06,2.12,.6)*rot(-.025,-.28,0)
		beam(m,"Ash oar",o*V(0,0,-7),o*V(0,0,5),.26,rail,timber)
		board(m,"Oar blade",o*cf(0,0,6.6),V(1.34,.29,3.44),oak)
	end
	assert(m:FindFirstChild("Thwart") and not m:FindFirstChildWhichIsA("Seat",true))
end
skiff("West tender",40,18,-.85,27,8.7,posts[2])
skiff("East tender",59,30,-.66,26,8.2,posts[4])
skiff("Beach dinghy",-72,-37,.78,23,7.4,nil)
assert((p*V(0,0,length)-V(81,5,78)).Magnitude<.01)

