-- The sea, village and basin share one swimmable water surface. Only exposed
-- terrain water inside the charted area is valid for casting.
local World = {}
local Fishing = require(game:GetService("ReplicatedStorage"):WaitForChild("Fishing"))
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Terrain = workspace.Terrain
local V, cf, rot, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, tau = math.sin, math.cos, 2 * math.pi
local M = Enum.Material
local sand, cream, wood, beam, navy = rgb(249,209,135),rgb(255,243,204),rgb(184,113,65),rgb(94,58,51),rgb(22,58,74)
local coral, mint, gold, blue, purple = rgb(242,89,69),rgb(40,202,169),rgb(255,184,46),rgb(58,148,217),rgb(157,108,220)
local leaf, lime, pine, stone, shale = rgb(23,139,97),rgb(130,206,78),rgb(36,89,96),rgb(116,129,133),rgb(57,72,100)
local rng = Random.new(5931)
local function rand(a,b) return rng:NextNumber(a,b) end
local root
local function group(name,parent)
	local obj = Instance.new("Model")
	obj.Name = name
	obj.Parent = parent or root
	return obj
end
local function part(parent,name,frame,x,y,z,color,mat,solid,shape)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.CanCollide=solid == true
	p.CanTouch=false
	p.CanQuery=p.CanCollide
	p.Size=V(x,y,z)
	p.Color=color
	p.Material=mat or M.SmoothPlastic
	p.CFrame=frame
	p.Shape=shape or Enum.PartType.Block
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local function round(parent,frame,x,y,z,c,m,solid)
	local p=part(parent,"Round",frame,x,y,z,c,m,solid)
	local mesh=Instance.new("SpecialMesh")
	mesh.MeshType=Enum.MeshType.Sphere
	mesh.Parent=p
	return p
end
local function post(parent,frame,h,d,c,m,solid)
	return part(parent,"Column",frame*rot(0,0,tau/4),h,d,d,c,m,solid,Enum.PartType.Cylinder)
end
local function panel(parent,frame,w,h,title,tint,menu)
	local board=part(parent,title,frame,w,h,.35,navy,M.Wood)
	local gui=Instance.new("SurfaceGui")
	gui.Face=Enum.NormalId.Front
	gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud=32
	gui.LightInfluence=0
	gui.MaxDistance=110
	gui.Parent=board
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(.94,.86)
	label.Position=UDim2.fromScale(.03,.07)
	label.TextScaled=true
	label.TextWrapped=true
	label.Font=Enum.Font.GothamBold
	label.BackgroundTransparency=1
	label.Text=title
	label.TextColor3=cream
	label.Parent=gui
	local back=gui:Clone()
	back.Face=Enum.NormalId.Back
	back.Parent=board
	for _,s in {-1,1} do
		part(parent,"Brass",frame*cf(0,s*h/2,0),w+.3,.16,.48,tint)
	end
	if menu then
		local prompt=Instance.new("ProximityPrompt")
		prompt.ActionText="Open"
		prompt.ObjectText=title
		prompt.MaxActivationDistance=11
		prompt.RequiresLineOfSight=false
		prompt:SetAttribute("Menu",menu)
		prompt.Parent=board
	end
	return board
end
local function sign(frame,title,menu,tint,w)
	post(root,frame*cf(0,2.3,.2),5,.46,wood,M.Wood)
	panel(root,frame*cf(0,4.4,0),w or 9,2.45,title,tint or gold,menu)
end
local function lantern(parent,f)
	local bulb=post(parent,f,1.18,.86,gold,M.Neon)
	for _,s in {-1,1} do post(parent,f*cf(0,s*.62,0),.2,1.14,navy) end
	local glow=Instance.new("PointLight")
	glow.Brightness=.75
	glow.Color=gold
	glow.Range=10
	glow.Parent=bulb
end
local function palm(x,y,z,k)
	local m=group("Date palm")
	local f=cf(x,y-.5,z)*rot(0,rand(0,tau),0)
	for i=1,5 do
		f*=rot(0,0,i<3 and .13 or -.08)
		post(m,f*cf(0,1.52*k,0),3.25*k,(2.3-.17*i)*k,i%2==0 and wood or rgb(154,91,49),M.Wood,i<3)
		f*=cf(0,3*k,0)
	end
	for i=1,8 do
		local frond=f*rot(0,i*tau/8,0)*rot(0,0,i%2==0 and .53 or .25)
		local c=({lime,leaf,rgb(75,181,74)})[i%3+1]
		round(m,frond*cf(2.5*k,0,0),7*k,1.18*k,3.6*k,c)
		round(m,frond*cf(5*k,0,0)*rot(0,0,-.93)*cf(2*k,0,0),6.8*k,.82*k,2.6*k,c)
		if i%3==1 then round(m,frond*cf(1*k,-k,0),1.65*k,1.86*k,1.65*k,beam) end
	end
end
local function flowers(x,y,z,k,night)
	local f=cf(x,y+1.85,z)*rot(0,rand(0,tau),0)
	local c=night and purple or ({gold,coral,cream})[rng:NextInteger(1,3)]
	for i=-1,1 do
		round(root,f*cf(i*k,.65*k,0)*rot(0,0,-i*.7),1.1*k,2.25*k,1.15*k,night and pine or leaf)
	end
	for i=1,4 do
		round(root,f*rot(0,i*tau/4,0)*cf(.54*k,1.85*k,0),1.18*k,.68*k,1.1*k,c,night and M.Neon or M.SmoothPlastic)
	end
	round(root,f*cf(0,2.08*k,0),.86*k,.71*k,.86*k,gold)
end
local function rock(x,y,z,k,night)
	local f=cf(x,y,z)*rot(rand(-.3,.3),rand(0,tau),.18)
	part(root,"Outcrop",f,k,k*.85,k*1.35,night and shale or stone,M.Slate,true)
	part(root,"Moss",f*cf(0,.43*k,0),k*1.04,k*.14,k*1.32,night and pine or lime,M.Grass)
end
local function dock(x,z,length,width)
	local m=group("Jetty")
	for i=1,length,2 do
		part(m,"Deck",cf(x,3.8,z+i),width,.45,1.98,i%4==1 and wood or rgb(201,134,82),M.Wood,true)
	end
	for i=1,length,10 do
		for _,s in {-1,1} do
			local f=cf(x+s*(width/2-.35),1,z+i)
			post(m,f,8,1,beam,M.Wood,true)
			post(m,f*cf(0,3.5,0),.54,1.08,cream,M.Fabric)
			if i==1 or i>=length-9 then lantern(m,f*cf(0,4.76,0)) end
		end
	end
end
local function buoy(x,z,c)
	local f=cf(x,.45,z)
	round(root,f,2.25,1.6,2.25,c)
	post(root,f*cf(0,.9,0),1.1,.5,cream)
	round(root,f*cf(0,1.6,0),.67,.67,.67,c,M.Neon)
end
local function harbor()
	local m=group("Tidebound arch")
	for _,s in {-1,1} do
		local f=cf(s*10,4,-84)
		post(m,f*cf(0,6.5,0),15,1,beam,M.Wood,true)
		lantern(m,f*cf(0,14.6,0))
		for i=1,3 do
			post(m,f*cf(0,10+i*.5,0),.29,1.15,sand,M.Fabric)
			flowers(10*s,4,-80+i*3.4,rand(.86,1.22))
		end
		for i=1,2 do
			local barrel=f*cf(s*i*2.54,1.7,1.8*i)
			post(m,barrel,3.56,2.65,wood,M.WoodPlanks,true)
			for _,j in {-1,1} do post(m,barrel*cf(0,j*1.13,0),.3,2.73,navy) end
		end
		for i=1,10 do
			local a=rand(-1.42,.36)
			local x,z=s*(16+i*6),-math.sqrt(95^2-(16+i*6)^2)
			round(m,cf(x,.13,z)*rot(0,a*.24,0),rand(4,7),.29,1.3,cream).Transparency=.42
			if i%2==1 then
				rock(x,2,z+3,rand(3,6))
				flowers(x,4,z+13,1.28)
			end
		end
	end
	part(m,"Lintel",cf(0,16.2,-84),22,1,1,beam,M.Wood,true)
	panel(m,cf(0,16.6,-84.7),15,2.8,"TIDEBOUND ISLES",gold)
	for i=-7,7 do
		local x=i*1.3
		local y=12.9+x*x*.028
		local f=cf(x,y,-84)*rot(0,0,x*.054)
		part(m,"Cord",f,1.57,.12,.12,sand)
		part(m,"Flag",f*cf(0,-.72,0),1.03,1.48,.13,({coral,gold,mint,cream})[i%4+1],M.Fabric)
	end
end
local function shop(x,z,tint,title,menu)
	local m=group(title)
	local f=cf(x,6,z)*rot(0,math.sign(x)*tau/4,0)
	part(m,"Floor",f*cf(0,.36,0),21,.86,15,wood,M.WoodPlanks,true)
	part(m,"Cabin",f*cf(0,5,2),18,9,9,cream,M.WoodPlanks,true)
	for _,s in {-1,1} do
		post(m,f*cf(s*8.5,4.85,-6.5),9.4,.76,beam,M.Wood,true)
		part(m,"Glass",f*cf(s*5,5,-2.6),5.4,4,.2,navy,M.Glass)
		for _,j in {-1,1} do
			part(m,"Shutter",f*cf(s*5+3*j,5,-2.8),.85,4.8,.3,tint,M.WoodPlanks)
			part(m,"Frame",f*cf(s*5+j,5,-2.85),.16,4,.24,cream)
		end
		part(m,"Roof",f*cf(0,11,4*s)*rot(s*.38,0,0),22,.95,9.8,tint,M.WoodPlanks,true)
		lantern(m,f*cf(s*8.45,7,-7.07))
	end
	part(m,"Ridge",f*cf(0,12.92,0),22,.7,.9,cream,M.Wood)
	for i=-5,5 do
		local c=i%2==0 and tint or cream
		part(m,"Awning",f*cf(i*1.8,8,-6)*rot(-.22,0,0),1.8,.36,5,c,M.Fabric)
		round(m,f*cf(i*1.8,7.45,-8.44),1.84,1.36,.4,c,M.Fabric)
	end
	part(m,"Counter",f*cf(0,2,-6.8),15,2.5,1.7,tint,M.WoodPlanks,true)
	part(m,"Countertop",f*cf(0,3.48,-6.8),15.6,.5,2.2,cream,M.Wood,true)
	panel(m,f*cf(0,5.45,-8),11,2.18,title,gold,menu)
	if menu=="bag" then
		local g=f*cf(-6,3.4,-5.2)
		part(m,"Harbor keeper",g,2.3,2.9,1.5,navy)
		round(m,g*cf(0,2,0),2.14,2.08,2.14,rgb(193,121,75))
		for _,s in {-1,1} do
			round(m,g*cf(.4*s,2,-1),.19,.23,.18,navy)
			round(m,g*cf(s*1.22,.55,-.95),.8,.84,1.65,rgb(193,121,75))
		end
		post(m,g*cf(0,2.75,0),.27,3.8,sand)
		post(m,g*cf(0,3.14,0),.85,2.23,sand)
		post(m,g*cf(0,2.98,0),.28,2.3,coral)
	elseif menu=="rod" then
		for i=1,3 do
			local p=f*cf(i*.92-8,5,-8.7)*rot(0,0,.14*i)
			post(m,p,9,.18,beam)
			round(m,p*cf(.32,-2.5,0),.76,.76,.46,gold)
		end
	else
		for _,s in {-1,1} do
			part(m,"Stock",f*cf(s*6.46,4.29,-6.9),1.8,1.1,1.64,tint)
			part(m,"Lid",f*cf(s*6.46,4.98,-6.9),1.97,.32,1.71,cream)
		end
	end
end
local function village()
	Terrain:FillCylinder(cf(0,-12,0),28,93,M.Sand)
	Terrain:FillCylinder(cf(0,0,0),4,78,M.Grass)
	Terrain:FillCylinder(cf(-50,0,14),40,24,M.Air)
	Terrain:FillCylinder(cf(-50,-10,14),20,24,M.Water)
	for i=1,18 do
		local a=i*tau/18
		local x,z=78*cos(a),78*sin(a)
		if z>39 then
			local r=rand(14,26)
			Terrain:FillBall(V(x,1,z),r,M.Grass)
			palm(x,r,z,.95)
		elseif math.abs(x)>27 then
			palm(x,3,z,rand(.78,1.25))
			rock(x-3,4,z,rand(3,7))
		end
	end
	for _,p in {{14,-82},{-17,-80},{-45,-40},{46,-29},{-17,-10},{20,-5},{36,35},{-20,36},{-62,-15},{64,3}} do
		palm(p[1],4,p[2],rand(.8,1.4))
	end
	for i=1,72 do
		local x,z=rand(-70,70),rand(-74,55)
		if x*x+z*z<74^2 and (x+50)^2+(z-14)^2>26^2 and (math.abs(x)>41 or math.abs(x)>11 and z>-9 and math.abs(z-14)>7) then
			flowers(x,4,z,rand(.65,1.3),false)
		end
	end
	part(root,"Coral lane",cf(0,6,-27),17,.4,105,sand,M.Sand,true)
	part(root,"Pond trail",cf(9,6,14),70,.34,9,sand,M.Sand,true)
	for _,z in {-56,-26} do
		part(root,"Market lane",cf(0,6,z),39,.28,16,sand,M.Sand,true)
	end
	for _,s in {-1,1} do
		for z=-71,5,4 do
			if math.abs(z+56)>8 and math.abs(z+26)>8 then
				flowers(s*9.5,4.2,z,rand(.95,1.27),false)
				round(root,cf(s*11,6.35,z),5,2.6,5,leaf)
			end
		end
		for z=-75,8,5 do
			round(root,cf(7*s,6.19,z)*rot(0,rand(-.45,.45),0),1.8,.46,3.2,cream)
		end
		for _,z in {-42,-8} do palm(14*s,4,z,rand(.85,1.26)) end
	end
	shop(-26,-56,coral,"Sell fish","bag")
	shop(26,-56,mint,"Rod workshop","rod")
	shop(-26,-26,blue,"Coolers","cooler")
	shop(26,-26,gold,"Fishing tackle","hook")
	sign(cf(12,6,-15)*rot(0,tau/4,0),"Sinkers","sinker",mint)
	-- Open field guide kiosk, a gilt leaping fish on display.
	local f=cf(0,6,22)
	post(root,f,1.3,15,cream,M.Marble,true)
	post(root,f*cf(0,1.5,0),2.1,7,navy,M.Marble,true)
	local fish=f*cf(0,6,0)*rot(0,0,.39)
	round(root,fish,8,4,2,gold,M.Metal)
	for _,s in {-1,1} do
		round(root,fish*cf(-4,s,0)*rot(0,0,-s*.61),4,1.5,1,gold)
		round(root,fish*cf(2,.6,s*.82),.55,.55,.55,navy)
	end
	panel(root,f*cf(0,3,-4),11,2.25,"Bestiary",gold,"book")
	local dais=cf(44,6,14)
	for i=0,2 do post(root,dais*cf(0,.5+i,0),1,18-i*3,i==1 and gold or cream,M.Marble,true) end
	for _,s in {-1,1} do
		post(root,dais*cf(s*5,7,0),9,1.65,cream,M.Marble,true)
		post(root,dais*cf(s*5,11,0),.8,2.4,gold)
	end
	panel(root,dais*cf(0,6,0)*rot(0,tau/4,0),10,2.75,"Level rewards",gold,"level")
	sign(cf(-24,6,14)*rot(0,-tau/4,0),"Pearl Pond\nCast by the floats",nil,mint,10)
	for i=1,8 do
		local a=i*tau/8
		buoy(-50+17*cos(a),14+17*sin(a),mint)
	end
	-- Striped beacon on the headland.
	local l=cf(55,4,-47)
	for i=1,6 do
		post(root,l*cf(0,i*5-2.5,0),5,16-i,i%2==0 and coral or cream,M.Brick,true)
	end
	post(root,l*cf(0,30,0),1,15,navy,M.Metal,true)
	post(root,l*cf(0,33,0),5,8,gold,M.Neon)
	post(root,l*cf(0,36,0),1,12,navy)
	round(root,l*cf(0,36,0),10,7,10,coral)
	for i=1,8 do post(root,l*rot(0,i*tau/8,0)*cf(4.2,33,0),6,.4,navy) end
	dock(0,-122,46,16)
	part(root,"Landing",cf(0,5,-94)*rot(-.26,0,0),14,.46,9,wood,M.WoodPlanks,true)
	harbor()
	dock(36,-263,18,12)
	sign(cf(40,4,-254)*rot(0,tau/4,0),"Open Ocean",nil,gold)
	local spawn=Instance.new("SpawnLocation")
	spawn.Name="Harbor"
	spawn.Anchored=true
	spawn.Transparency=1
	spawn.CanCollide=false
	spawn.CanQuery=false
	spawn.Neutral=true
	spawn.Duration=0
	spawn.Size=V(3,.2,2)
	spawn.CFrame=cf(0,4.12,-117.5)
	spawn.Parent=root
	sign(cf(-6.6,4,-94)*rot(0,-.65,0),"Hold to cast\nRelease over water",nil,mint,10)
	sign(cf(6.6,4,-94)*rot(0,.65,0),"Shore fishing\nSell in town",nil,gold,9)
	sign(cf(-6,4,-103)*rot(0,-2.35,0),"Launch boat","boat",mint)
	sign(cf(6,4,-103)*rot(0,2.35,0),"Basin pass","island",purple)
	for _,s in {-1,1} do
		for i=0,4 do buoy(s*(19+i*12),-127+i*4,coral) end
		for i=0,4 do buoy(s*24,-182-i*48,i==0 and gold or mint) end
	end
end
local function falls(x,z,h,w)
	local f=cf(x,0,z)
	part(root,"Headwater",f*cf(0,h/2-2,-11),w+6,h+4,20,shale,M.Slate,true)
	for i=-2,2 do
		local g=f*cf(i*w/5,0,rand(0,1.4))
		part(root,"Cascade",g*cf(0,h/2,0),w*.22,h+2,2.3,i%2==1 and rgb(146,222,241) or rgb(95,189,233),M.Glass).Transparency=.23
		part(root,"Spray",g*cf(0,h/2,1.32),.24,h-3,.25,cream,M.Neon)
		round(root,g*cf(0,.35,1),w*.43,rand(2,4),5.5,cream)
	end
	local mist=Instance.new("ParticleEmitter")
	mist.Texture="rbxasset://textures/particles/smoke_main.dds"
	mist.Lifetime=NumberRange.new(1.3,2)
	mist.Speed=NumberRange.new(4,8)
	mist.Rate=24
	mist.Size=NumberSequence.new(4,10)
	mist.SpreadAngle=Vector2.new(45,45)
	mist.Transparency=NumberSequence.new(.65,1)
	mist.Color=ColorSequence.new(rgb(184,234,255))
	mist.Parent=part(root,"Mist",f*cf(0,1,3),w,1,3,cream)
	mist.Parent.Transparency=1
end
local function basin()
	Terrain:FillCylinder(cf(0,-18,-540),40,126,M.Slate)
	Terrain:FillCylinder(cf(0,-2,-540),8,118,M.Ground)
	Terrain:FillCylinder(cf(0,0,-540),80,82,M.Air)
	Terrain:FillCylinder(cf(0,-20,-540),40,82,M.Water)
	Terrain:FillBlock(cf(0,0,-432),V(44,52,72),M.Air)
	Terrain:FillBlock(cf(0,-12,-432),V(44,24,72),M.Water)
	Terrain:FillCylinder(cf(86,0,-560),48,19,M.Air)
	Terrain:FillCylinder(cf(86,-12,-560),24,19,M.Water)
	for i=0,36 do
		local a=-.70+i*.126
		local h=rand(38,95)+33*math.max(0,sin(a))
		local r=126+rand(-4,9)
		local x,z=r*cos(a),-540-r*sin(a)
		local f=cf(x,h/2-9,z)*rot(0,a,0)
		local c=i%2==0 and shale or rgb(70,82,114)
		part(root,"Crownspire",f,34,h+14,rand(25,40),c,M.Slate,true)
		local spur=f*cf(-3,h*.24,0)*rot(.2,0,-.42)
		part(root,"Cliff face",spur,29,h*.77,28,c,M.Slate,true)
		part(root,"Ledge",spur*cf(0,h*.38,0),30,5,29,h>90 and cream or pine,M.Rock,true)
		part(root,"Peak",f*cf(0,h*.5,0)*rot(.14,0,.35),25,32,23,h>95 and cream or pine,M.Rock,true)
		if math.abs(z+560)>24 or x<0 then
			rock(x*.76,5,-540+(z+540)*.76,rand(7,17),true)
			local p=cf(x*.72,4,-540+(z+540)*.72)
			local k=rand(.7,1.5)
			post(root,p*cf(0,5*k,0),11*k,1.4*k,beam,M.Wood)
			for j=1,3 do
				local d=k*(14-j*2)
				round(root,p*cf(0,(5+j*3)*k,0),d,d,d,j==3 and rgb(48,139,120) or pine)
			end
		end
	end
	falls(-34,-609,51,16)
	falls(29,-611,65,20)
	falls(49,-600,38,9)
	for i=1,12 do
		local a=i*tau/12
		buoy(cos(a)*33,-540+sin(a)*33,purple)
	end
	-- A low stone arch screens a luminous pocket behind the eastern shore.
	part(root,"Grotto roof",cf(90,19,-560),46,10,49,shale,M.Slate,true)
	for _,s in {-1,1} do
		rock(76,4,-560+s*16,16,true)
		for j=1,5 do
			local f=cf(71+j*5,13,-560+s*rand(6,14))*rot(0,0,rand(-.4,.4))
			part(root,"Moonstone",f,1.6,rand(4,11),1.6,j%2==1 and purple or mint,M.Neon)
		end
	end
	dock(92,-566,14,7)
	dock(30,-436,28,12)
	sign(cf(34,4,-425)*rot(0,math.pi,0),"Launch boat","boat",mint)
	sign(cf(30,4,-450),"Crownwater Basin\nViolet ring • deep", "island",purple,14)
	dock(30,-511,50,10)
	dock(18,-527,20,10)
	part(root,"Gangway",cf(24,3.8,-509),7,.4,4,wood,M.WoodPlanks,true)
	sign(cf(34,4,-499)*rot(0,tau/4,0),"Deep water",nil,purple)
	for i=1,20 do
		part(root,"Lookout stair",cf(-33-i*1.7,3.5+i,-467),2.1,1.2,7,wood,M.Wood,true)
	end
	part(root,"Overlook",cf(-75,24,-467),16,1.3,15,wood,M.WoodPlanks,true)
	for _,s in {-1,1} do
		post(root,cf(-75+6*s,11,-472),30,1.5,beam,M.Wood,true)
		lantern(root,cf(-75+6*s,27,-472))
	end
	sign(cf(-37,4,-462),"Overlook",nil,gold)
	for i=1,38 do
		local a=rand(.43,2.7)
		local x,z=100*cos(a),-540+100*sin(a)
		if math.abs(x)>40 then flowers(x,4,z,rand(.65,1.6),true) end
	end
end
function World.scenery()
	if workspace:FindFirstChild("Isles") then return end
	root=Instance.new("Folder")
	root.Name="Isles"
	Terrain.WaterColor=rgb(24,162,180)
	Terrain.WaterTransparency=.43
	Terrain.WaterWaveSize=.16
	Terrain.WaterWaveSpeed=10
	Terrain.WaterReflectance=.28
	Terrain:SetMaterialColor(M.Sand,sand)
	Terrain:SetMaterialColor(M.Grass,rgb(120,192,92))
	Terrain:SetMaterialColor(M.Ground,rgb(63,103,105))
	Terrain:FillBlock(cf(0,-38,-260),V(1200,4,1360),M.Sand)
	Terrain:FillBlock(cf(0,-44,-540),V(220,8,220),M.Slate)
	Terrain:FillBlock(cf(0,-18,-260),V(1200,36,1360),M.Water)
	Lighting.ClockTime=14.8
	Lighting.Brightness=2.55
	Lighting.GlobalShadows=true
	Lighting.OutdoorAmbient=rgb(150,156,166)
	Lighting.Ambient=rgb(123,126,149)
	local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density=.26
	atmosphere.Haze=1.28
	atmosphere.Color=rgb(199,236,255)
	atmosphere.Decay=rgb(145,202,230)
	atmosphere.Parent=Lighting
	village()
	basin()
	root.Parent=workspace
end
local chart = RaycastParams.new()
chart.FilterType = Enum.RaycastFilterType.Include
if workspace:FindFirstChild("Isles") then chart.FilterDescendantsInstances={Terrain,workspace.Isles} end
local function water(pos)
	if math.abs(pos.X)>560 or math.abs(pos.Z+260)>636 then return false end
	local hit=workspace:Raycast(V(pos.X,10,pos.Z),V(0,-14,0),chart)
	return hit and hit.Material==M.Water and math.abs(hit.Position.Y)<1.8
end
World.near=Fishing.zone
local fleet={}
function World.zone(pos)
	local key=Fishing.waterZone(pos,water)
	if not key then return nil end
	for _,boat in fleet do
		local p=boat.hull.CFrame:PointToObjectSpace(pos)
		if math.abs(p.X)<boat.hull.Size.X/2 and math.abs(p.Z)<boat.hull.Size.Z/2+2 then return nil end
	end
	return key
end

function World.target(origin,direction,distance,power,camera)
	local pos=Fishing.target(origin,direction,distance,power,camera)
	if not pos or not World.zone(pos) then return nil end
	return Fishing.clearArc(origin,pos,power,chart)
end
local landings={
	Shore=cf(0,8,-117.5),Pond=cf(-23,8,9)*rot(0,tau/4,0),
	Ocean=cf(36,8,-254),Basin=cf(30,8,-476)*rot(0,.78,0),
	Deep=cf(18,8,-522)*rot(0,.78,0),Grotto=cf(92,8,-559)*rot(0,tau/4,0),
}
function World.teleport(player,key)
	local character=player.Character
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	if hum and landings[key] then
		if hum.Sit then
			hum.Sit=false
			task.wait(.12)
		end
		character:PivotTo(landings[key])
	end
end

function World.removeBoat(player)
	local b=fleet[player]
	if b then
		fleet[player]=nil
		b.model:Destroy()
	end
end
local function boatAt(f,spec)
	local m=group(spec.name,workspace)
	local large=spec.seats>2
	local color=({Rowboat=wood,Skiff=coral,Ferry=mint,["Abyssal Cutter"]=navy})[spec.name]
	if spec.aurora then color=rgb(135,84,225) end
	local length=large and 16 or 13
	local width=large and 10 or 8
	local hull=part(m,"Keel",f,width,1.8,length,color,M.Wood,true)
	m.PrimaryPart=hull
	part(m,"Floor",f*cf(0,.93,0),width-.45,.32,length-.35,sand,M.WoodPlanks,true)
	round(m,f*cf(0,0,-length/2),width,2,5,color,M.Wood,true)
	for _,s in {-1,1} do
		local edge=f*cf(s*(width/2-.26),1.5,0)
		part(m,"Gunwale",edge,.56,1.5,length,color,M.Wood,true)
		part(m,"Trim",edge*cf(0,.7,0),.66,.24,length+.3,cream)
		if large then
			for _,z in {-5,5} do post(m,edge*cf(0,2.75,z),6,.3,beam) end
			part(m,"Canvas",f*cf(2.5*s,7.5,0),5,.46,11,color,M.Fabric)
			part(m,"Stripe",f*cf(s*3,7.75,0),1,.1,11,cream)
		elseif spec.name=="Rowboat" then
			local oar=edge*rot(.27,0,0)
			post(m,oar*rot(tau/4,0,0),12,.35,beam,M.Wood)
			round(m,oar*cf(0,0,5),1.26,.42,4,beam,M.Wood)
		else
			part(m,"Outboard",f*cf(2*s,.4,length/2),2.8,3,2.5,navy,M.Metal)
		end
	end
	lantern(m,f*cf(0,2,-length/2))
	local helm
	for i=1,spec.seats do
		local seat=Instance.new(i==1 and "VehicleSeat" or "Seat")
		if i==1 then
			seat.HeadsUpDisplay=false
			helm=seat
		end
		seat.Name=i==1 and "Helm" or "Passenger"
		seat.Color=i==1 and gold or beam
		seat.Size=V(2.6,.76,2.8)
		seat.CFrame=f*cf(large and (i%2==1 and -1.8 or 1.8) or 0,1.52,i<=spec.seats/2 and -2.7 or 2.7)
		seat.Parent=m
	end
	-- One anchored root keeps seats, passengers and hull together on the server.
	for _,p in m:GetChildren() do
		if p~=hull then
			local weld=Instance.new("WeldConstraint")
			weld.Part0=hull
			weld.Part1=p
			weld.Parent=p
			p.Anchored=false
		end
	end
	local wake=Instance.new("ParticleEmitter")
	if spec.aurora then
		wake.Color=ColorSequence.new(rgb(119,255,235),rgb(179,110,255))
		wake.LightEmission=.7
	end
	wake.Texture="rbxasset://textures/particles/smoke_main.dds"
	wake.Speed=NumberRange.new(2,4)
	wake.Size=NumberSequence.new(2,4)
	wake.Transparency=NumberSequence.new(.45,1)
	wake.Lifetime=NumberRange.new(.6,1)
	wake.Rate=0
	local stern=Instance.new("Attachment")
	stern.Position=V(0,0,length/2)
	stern.Parent=hull
	wake.Parent=stern
	return {model=m,hull=hull,seat=helm,wake=wake,speed=spec.speed,velocity=0}
end
local function navigable(f,owner)
	local p=f.Position
	if not water(p) then return false end
	for _,x in {-4,4} do
		for _,z in {-7,7} do
			if not water(f*V(x,0,z)) then return false end
		end
	end
	for player,b in fleet do
		if player~=owner and (p-b.hull.Position).Magnitude<13 then return false end
	end
	return true
end
function World.spawnBoat(player,spec)
	if not spec then return "Choose a boat first." end
	local char=player.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not hum or not hum.RootPart or hum.Health<=0 then return "Try launching again in a moment." end
	if hum.Sit then return "Jump out of your seat first." end
	local origin=hum.RootPart.Position
	if World.near(origin)=="Pond" then return "Launch at the harbor or out at sea." end
	local p=V(origin.X,.23,origin.Z)
	local heading=origin.Z< -395 and math.pi or 0
	for _,radius in {15,23,31,39} do
		for i=0,11 do
			local a=tau*i/12
			local f=cf(p+V(cos(a),0,sin(a))*radius)*rot(0,heading,0)
			if World.near(f.Position)~="Pond" and navigable(f,player) then
				World.removeBoat(player)
				local b=boatAt(f,spec)
				fleet[player]=b
				b.seat:GetPropertyChangedSignal("Occupant"):Connect(function()
					b.last=nil
					local rider=b.seat.Occupant
					if rider and rider.Parent~=player.Character then rider.Sit=false end
				end)
				char:PivotTo(b.seat.CFrame*cf(0,2,0))
				b.seat:Sit(hum)
				return "Steer with movement controls. Jump to disembark."
			end
		end
	end
	return "Move closer to open water to launch."
end
local function sail(dt)
	dt=math.min(dt,.1)
	for player,b in fleet do
		local seat=b.seat
		if not seat.Occupant or seat.Occupant.Parent~=player.Character then
			b.velocity=0
			b.wake.Rate=0
			continue
		end
		local fresh=b.last and os.clock()-b.last<.45
		local steer=fresh and b.steer or seat.SteerFloat
		local throttle=fresh and b.throttle or seat.ThrottleFloat
		b.velocity+=(throttle*b.speed-b.velocity)*math.min(1,5*dt)
		b.wake.Rate=math.abs(b.velocity)*.84
		if math.abs(b.velocity)<.04 and math.abs(steer)<.01 then continue end
		local f=b.hull.CFrame*rot(0,-steer*2*dt,0)
		local nextFrame=f*cf(0,0,-b.velocity*dt)
		if navigable(nextFrame,player) then
			b.hull.CFrame=nextFrame
		else
			b.velocity=0
			b.hull.CFrame=f
		end
	end
end
function World.build()
	World.scenery()
	chart.FilterDescendantsInstances={Terrain,workspace.Isles}
	local helm=Instance.new("RemoteEvent")
	helm.Name="Helm"
	helm.OnServerEvent:Connect(function(player,t,s)
		local b=fleet[player]
		if not b or not b.seat.Occupant or b.seat.Occupant.Parent~=player.Character then return end
		if type(t)=="number" and type(s)=="number" and math.abs(t)<=1 and math.abs(s)<=1 then
			b.throttle,b.steer,b.last=t,s,os.clock()
		end
	end)
	helm.Parent=game:GetService("ReplicatedStorage")
	RunService.Heartbeat:Connect(sail)
	local function characterAdded(character)
		local hum=character:WaitForChild("Humanoid",10)
		if not hum then return end
		local walk=hum.WalkSpeed
		hum.StateChanged:Connect(function(old,new)
			if new==Enum.HumanoidStateType.Swimming then
				walk=hum.WalkSpeed
				hum.WalkSpeed=8
			elseif old==Enum.HumanoidStateType.Swimming then
				hum.WalkSpeed=walk
			end
		end)
	end
	local function add(player)
		player.CharacterAdded:Connect(characterAdded)
		if player.Character then task.spawn(characterAdded,player.Character) end
	end
	Players.PlayerAdded:Connect(add)
	for _,player in Players:GetPlayers() do add(player) end
end
return World
