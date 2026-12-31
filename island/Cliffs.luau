local cliffs=root.Cliffs
cliffs:ClearAllChildren()
local geo=game:GetService("GeometryService")
local rng=Random.new(7753)
local function rnd(a,b) return rng:NextNumber(a,b) end
local templates={}
local stage=model(cliffs,"Stone cuts")
for i=1,11 do
	local cutters={}
	local master=part(stage,"Core",cf(0,295,0),V(20,20,20),rgb(91,86,77),M.Rock,true)
	for k=1,4 do
		local pivot=cf(rnd(-2,2),295+rnd(-2,2),rnd(-2,2))*rot(rnd(-1,1),rnd(-2,2),rnd(-.9,.9))
		table.insert(cutters,part(stage,"Facet",pivot,V(rnd(17,25),rnd(16,24),rnd(18,27)),master.Color,M.Rock))
	end
	local stone=master
	for _,cutter in cutters do
		stone=geo:IntersectAsync(stone,{cutter},{CollisionFidelity=Enum.CollisionFidelity.Hull,SplitApart=false})[1]
		stone.Parent=stage
	end
	stone.UsePartColor=true
	stone.Anchored=true
	stone.Parent=stage
	table.insert(templates,stone)
end
local palette={rgb(87,82,75),rgb(75,74,71),rgb(94,87,76),rgb(67,65,62),rgb(106,98,83),rgb(77,76,76)}
local function stone(m,f,w,h,d,solid,color)
	local a=templates[rng:NextInteger(1,#templates)]:Clone()
	a.Name=solid and "Fractured headland" or "Shingle"
	a.Size=V(w,h,d)
	a.CFrame=f
	a.Material=rng:NextNumber()<.71 and M.Rock or M.Slate
	a.Color=color or palette[rng:NextInteger(1,#palette)]
	a.CanCollide=solid
	a.CanQuery=solid
	a.CanTouch=false
	a.Parent=m
	return a
end
local fringe=model(cliffs,"Tidal skerries")
local function skerry(x,z,scale)
	local a=rnd(-1,1)
	for i=1,5 do
		local rad=i==1 and scale or scale*rnd(.18,.63)
		local px,pz=x,z
		if i>1 then px+=rnd(-scale,scale) pz+=rnd(-scale,scale) end
		stone(fringe,cf(px,-.5,pz)*rot(.3,a+rnd(-.4,.4),rnd(-.6,.6)),rad*1.25,rad*rnd(.73,1.33),rad,true)
	end
end
for _,s in {{-219,70,12},{-221,85,5},{-208,-68,12},{-184,-131,19},{-192,-109,9},{-192,-140,7},{-153,-165,12},{-33,-186,11},{173,-195,14},{188,-133,8},{192,-105,13},{224,-11,9},{204,115,11},{154,177,9},{58,182,11},{86,150,13},{-98,120,14},{-121,87,8},{-136,39,12},{-111,-2,7}} do skerry(table.unpack(s)) end
-- x, z, width along ridge, relief, depth, yaw, tilt. Clusters interlock,
-- with a coherent bedding direction and smaller debris below the high faces.
local function cluster(m,x,z,w,h,d,angle,tilt)
	local y=math.max(-2,ground(x,z))
	local f=cf(x,y,z)*rot(0,angle,0)
	for i=1,7 do
		local u=i==1 and 0 or rnd(-.62,.62)
		local v=i==1 and 0 or rnd(-.48,.48)
		local pos=f*V(w*u,0,d*v)
		local floor=math.max(-3,ground(pos.X,pos.Z))
		local k=i==1 and 1 or rnd(.38,.84)
		local top=math.max(floor+4,y+h*(.29+.23*k-.37*math.abs(u)-.24*math.abs(v)))
		local height=math.max(top-floor+6,h*k)
		local yaw=angle+rnd(-.36,.36)
		local pivot=cf(pos.X,top-height*.5,pos.Z)*rot(0,yaw,0)*rot(rnd(-.45,.45),0,tilt+rnd(-.27,.27))
		local width=w*k*rnd(.46,.85)
		stone(m,pivot,width,height,d*k,true)
		if i%2==1 then
			local shelf=pivot*cf(-width*.34,height*rnd(-.04,.18),d*k*.16)
			stone(m,shelf*rot(.14,.16,.04),width*.67,height*rnd(.51,.84),d*k*.78,true)
		end
	end
end
local sections={
	{"West breakwater",{{-119,149,30,26,26,-.85,.52},{-141,131,38,23,29,-.55,.48},{-155,106,44,34,31,-.6,.45},{-175,92,31,25,28,-.6,.48},{-191,66,46,27,31,-1.08,.55},{-201,39,37,27,32,-1.1,.53},{-202,14,39,28,32,-1.27,.33},{-178,-8,39,18,24,-.5,.43},{-159,27,29,14,26,-.5,.42},{-150,78,21,16,19,-1.1,.42}}},
	{"Windward heights",{{-187,-32,44,31,28,1.3,.42},{-174,-65,49,36,32,1.18,.36},{-160,-100,48,38,38,1.08,.37},{-144,-127,55,36,41,.88,.41},{-123,-154,62,29,44,.55,.59},{-99,-171,44,29,42,.39,.52},{-74,-166,34,19,27,.28,.57},{-127,-97,44,19,27,.73,.46},{-50,-167,28,16,23,-.3,.38},{-28,-165,19,13,17,-.12,.26},{-4,-157,19,9,13,.03,.37}}},
	{"East bluff",{{84,-172,42,17,27,-.15,-.32},{106,-169,42,23,31,-.16,-.41},{138,-151,56,37,42,-.58,-.45},{157,-129,44,32,39,-.72,-.48},{167,-97,40,22,30,-1,-.5},{189,-59,32,15,26,-1.1,-.42},{199,-31,31,24,24,-1.5,-.4},{191,-2,36,21,24,1.39,-.32},{189,30,33,15,23,1.43,-.26}}},
	{"Lee point",{{196,62,34,19,32,1.4,-.52},{191,93,40,23,27,1.22,-.42},{178,121,39,22,33,1.19,-.4},{159,146,39,28,36,.8,-.53},{142,169,44,20,37,.44,-.51},{110,182,39,21,33,.38,-.43},{84,189,34,21,31,.51,-.45},{120,120,27,20,19,.6,-.44},{139,76,21,14,24,1.32,-.45},{122,48,28,13,17,-1.2,-.4},{112,26,19,10,15,-1.2,-.4}}}
}
for _,row in sections do
	local m=model(cliffs,row[1])
	for _,spec in row[2] do cluster(m,table.unpack(spec)) end
end
local beach=model(cliffs,"Beach scree")
for _,p in {{-134,19,8},{-123,-7,8},{-100,-46,5},{-90,-53,3},{-61,-64,2},{-12,-79,3},{9,-82,5},{38,-65,6},{42,-56,4},{61,-68,4},{115,-9,4},{161,56,5},{-116,-23,4}} do
	for i=1,13 do
		local x=p[1]+rnd(-9,9)
		local z=p[2]+rnd(-5,5)
		local r=p[3]*rnd(.14,1)^(i<4 and .5 or 1.9)
		local y=ground(x,z)
		if y>-.7 then stone(beach,cf(x,y,z)*rot(.14,rnd(-3,3),rnd(-.4,.4)),r*1.6,r*.88,r,r>4) end
	end
end
stage:Destroy()
