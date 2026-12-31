local C = require(script.Parent.Catalog)
local F = require(script.Parent:WaitForChild("Fishing"))
local V,cf,rot,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local white,ink,gold=rgb(255,251,213),rgb(12,32,52),rgb(255,196,57)
local neon=Enum.Material.Neon
local Visual={}
local owner=game:GetService("Players").LocalPlayer
local up=Vector3.yAxis
local seafoam=rgb(103,255,218)
local coral=rgb(255,101,70)
local function part(parent,name,size,color,shape,material)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.CanTouch=false
	p.CanCollide=false
	p.CanQuery=false
	p.CastShadow=false
	p.Shape=shape or Enum.PartType.Block
	p.Size=size
	p.Color=color
	p.Material=material or Enum.Material.SmoothPlastic
	p.Parent=parent
	return p
end
local ball=Enum.PartType.Ball
function Visual.fish(f,hidden)
	local i=f.species
	local def=C.fish[i]
	local m=Instance.new("Model")
	m.Name=hidden and "Unknown" or def.name
	local color=C.tint[f.mutation] or def.color
	local accent=C.tint[f.trait] or color:Lerp(white,.62)
	local shadow=color:Lerp(ink,.42)
	local h=({1.18,1.57,.83,1.36,.99})[i%5+1]
	local w=i==13 and 2.4 or .86+.08*(i%3)
	local function oval(x,y,z,a,b,c,tint,angle,mat)
		local p=part(m,"Scale",V(a,b,c),hidden and ink or tint,ball,hidden and Enum.Material.SmoothPlastic or mat)
		p.CFrame=cf(x,y,z)*rot(0,0,angle or 0)
		return p
	end
	m.PrimaryPart=oval(0,0,0,3,h,w,color,0,f.mutation and Enum.Material.Glass)
	oval(-.13,-h*.19,0,2.54,h*.61,w*.95,color:Lerp(white,.5))
	for _,side in {-1,1} do
		oval(1.53,side*.27,0,1.23,.5,.16,shadow,side*(.55+i%4*.1))
		oval(1.63,side*.28,.01,.93,.26,.19,accent,side*.72)
		oval(-.92,h*.089,side*w*.38,.38,.4,.17,white)
		oval(-.96,h*.09,side*w*.44,.26,.29,.12,ink)
		oval(-1.01,h*.14,side*w*.494,.085,.09,.045,white)
		oval(-.1,-.13,side*w*.5,1,.37,.17,shadow,-.42)
		for n=1,2+i%4 do
			oval(-.6+n*.32,h*.14,side*w*(.465-.012*n),.14,h*(.18+.13*(i%3)),.1,accent,-.33,f.trait and neon)
		end
	end
	for n=0,i%4 do
		oval(-.2+n*.28,h*.43,0,.37,.59+i%3*.15,.14,accent,-.53)
	end
	if def.name=="Parasol Ray" then
		for _,s in {-1,1} do
			oval(0,s*.59,0,1.6,1.26,.25,color,s*.46)
			oval(.3,s*.85,0,.88,.83,.2,accent,s*.46)
		end
	elseif def.zone=="Grotto" then
		oval(-1,h*.47,0,.08,.87,.08,accent,.66)
		oval(-1.28,h*.47+.34,0,.31,.31,.31,accent,0,neon)
	elseif def.zone=="Deep" then
		for n=0,6 do
			oval(-.6+n*.24,-h*.45,0,.12,.3+.32*math.sin(n*.52),.13,accent,.4,neon)
		end
	elseif def.zone=="Basin" then
		for _,s in {-1,1} do
			oval(.7,s*.49,0,1.6,.35,.12,accent,s*.44)
		end
	end
	if def.rarity>=6 then
		for n=1,12 do
			local angle=n*math.pi/6
			oval(.31+1.84*math.cos(angle),1.19*math.sin(angle),-.62,.18,.18,.18,gold,0,neon)
		end
	end
	if def.rarity>=5 or f.mutation then
		for n=-1,1 do oval(-.84+n*.24,h*.52+.1,0,.13,.55-math.abs(n)*.16,.16,gold,-n*.4,neon) end
		for n=1,3 do oval(1.44+n*.2,0,0,.28,.12,.14,accent,0,neon) end
	end
	return m
end
function Visual.preview(parent,f,hidden)
	local frame=Instance.new("ViewportFrame")
	frame.Size=UDim2.fromScale(1,1)
	frame.BackgroundTransparency=1
	frame.Ambient=rgb(192,203,225)
	frame.LightColor=white
	frame.LightDirection=V(-.4,-1,-.8)
	frame.ZIndex=parent.ZIndex
	local cam=Instance.new("Camera")
	cam.FieldOfView=32
	cam.Parent=frame
	frame.CurrentCamera=cam
	Visual.fish(f,hidden).Parent=frame
	local function fit()
		local size=frame.AbsoluteSize
		local dist=math.max(4.7,7.2*size.Y/math.max(1,size.X))
		cam.CFrame=cf(.24,.08,0)*rot(-.16,-.23,0)*cf(0,0,dist)
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	frame.Parent=parent
	fit()
end
local function node(p)
	local a=Instance.new("Attachment")
	a.Parent=p
	return a
end
local function beam(a,b,color,width)
	local line=Instance.new("Beam")
	line.Attachment0=a
	line.Attachment1=b
	line.Width0=width
	line.Width1=width*.68
	line.FaceCamera=true
	line.Color=ColorSequence.new(color)
	line.LightEmission=.32
	line.Parent=a
	return line
end
local function burst(pos,color,count)
	local p=part(workspace,"Spray",Vector3.one*.1,color)
	p.Transparency=1
	p.Position=pos
	local fx=Instance.new("ParticleEmitter")
	fx.Texture="rbxasset://textures/particles/sparkles_main.dds"
	fx.Color=ColorSequence.new(color,white)
	fx.LightEmission=.85
	fx.SpreadAngle=Vector2.new(62,62)
	fx.Speed=NumberRange.new(6,14)
	fx.Acceleration=V(0,-22,0)
	fx.Lifetime=NumberRange.new(.5,1.2)
	fx.Size=NumberSequence.new(.68,0)
	fx.Rate=0
	fx.Parent=p
	fx:Emit(count)
	game:GetService("Debris"):AddItem(p,2)
end
local function sound(parent,path,speed,volume)
	local s=Instance.new("Sound")
	s.SoundId="rbxasset://sounds/"..path
	s.PlaybackSpeed=speed
	s.Volume=volume or .5
	s.RollOffMaxDistance=105
	s.Parent=parent
	s:Play()
	game:GetService("Debris"):AddItem(s,3)
end
local function splash(pos,color,scale)
	burst(pos,color,math.floor(15*scale))
	local ring=part(workspace,"Foam",V(.035,.9,.9),color,Enum.PartType.Cylinder,neon)
	ring.CFrame=cf(pos+up*.12)*rot(0,0,math.pi/2)
	ring.Transparency=.34
	game:GetService("TweenService"):Create(ring,TweenInfo.new(.45),{
		Size=V(.035,scale*4,scale*4),Transparency=1
	}):Play()
	game:GetService("Debris"):AddItem(ring,.5)
end

local rods={}
local function remove(p)
	local rod=rods[p]
	if not rod then return end
	if rod.ik then
		rod.ik:Destroy()
		rod.goal:Destroy()
		rod.pole:Destroy()
	end
	rod.model:Destroy()
	rods[p]=nil
end
local function rig(p)
	if rods[p] then return rods[p] end
	local model=Instance.new("Model")
	model.Name="Fishing"
	model.Parent=workspace
	local tier=p:GetAttribute("Rod") or 1
	local tint=({rgb(178,115,66),rgb(53,206,156),rgb(190,115,253),rgb(41,223,255)})[tier]
	local rod={model=model,segments={},phase="carry",start=workspace:GetServerTimeNow(),
		tier=tier,aurora=p:GetAttribute("Aurora"),char=p.Character,lift=.89,bend=.08,arm=0,reach=0}
	rods[p]=rod
	for n=1,7 do
		local radius=.163-n*.012
		local bar=part(model,"Cane",V(radius,radius,1),n==1 and ink or n%3==0 and gold or tint,nil,tier>=3 and n%2==0 and neon)
		table.insert(rod.segments,bar)
	end
	rod.spool=part(model,"Reel",V(.28,.46,.46),gold,Enum.PartType.Cylinder,Enum.Material.Metal)
	rod.handle=part(model,"Grip",V(.19,.19,1.2),ink)
	rod.float=part(model,"Float",Vector3.one*.61,rgb(255,81,48),ball,neon)
	rod.cap=part(model,"Cap",V(.34,.56,.34),white,ball)
	rod.tip=node(rod.segments[7])
	rod.tip.Position=V(0,0,-.47)
	rod.line=beam(rod.tip,node(rod.float),white,.048)
	rod.line.Segments=12
	if p:GetAttribute("Aurora") then
		rod.float.Color=rgb(228,91,255)
		rod.cap.Color=rgb(61,255,217)
		rod.line.Color=ColorSequence.new(rod.float.Color,rod.cap.Color)
		rod.line.Width0=.085
	end
	rod.ring=part(model,"Ripple",V(.04,2,2),white,Enum.PartType.Cylinder,neon)
	rod.ring.Transparency=1
	rod.signal=Instance.new("BillboardGui")
	rod.signal.Size=UDim2.fromOffset(54,66)
	rod.signal.StudsOffset=V(0,2,0)
	rod.signal.AlwaysOnTop=true
	rod.signal.Enabled=false
	rod.signal.Parent=rod.cap
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.Font=Enum.Font.FredokaOne
	label.TextScaled=true
	label.TextColor3=gold
	label.TextStrokeTransparency=.05
	label.Text="!"
	label.Parent=rod.signal
	rod.label=label
	rod.dots={}
	if p==owner then
		for i=1,13 do
			local dot=part(model,"Guide",Vector3.one*(.12+.016*i),seafoam,ball,neon)
			dot.Transparency=1
			rod.dots[i]=dot
		end
	end
	return rod
end
local function positionFloat(rod,pos)
	rod.float.Position=pos
	rod.cap.Position=pos+up*.31
end

local function clearGuide(rod)
	for _,dot in rod.dots do dot.Transparency=1 end
	rod.ring.Transparency=1
	rod.signal.Enabled=false
	rod.signal.Size=UDim2.fromOffset(54,66)
	rod.signal.Parent=rod.cap
	rod.signal.StudsOffset=up*2
	rod.label.Text="!"
end
function Visual.charge(p,startTime,distance,level,island)
	if not startTime then
		local rod=rods[p]
		if rod and rod.phase=="charge" then
			clearGuide(rod)
			-- Hold the backswing through the round trip to the server.
			rod.phase="release"
			rod.start=workspace:GetServerTimeNow()
		end
		return
	end
	local rod=rig(p)
	rod.phase="charge"
	rod.start=startTime
	rod.distance=distance
	rod.level=level or 1
	rod.island=island
	rod.returnFrom=nil
	rod.nextCheck=0
	rod.signal.Enabled=true
	rod.signal.Size=UDim2.fromOffset(31,31)
	rod.signal.Parent=rod.ring
	rod.signal.StudsOffset=up*1.2
end

-- Preview uses the same surface and arc tests. The server also checks boats and fish pools.
local chart=RaycastParams.new()
chart.FilterType=Enum.RaycastFilterType.Include
local function water(pos)
	if math.abs(pos.X)>560 or math.abs(pos.Z+260)>636 then return false end
	local hit=workspace:Raycast(pos+up*10,-up*14,chart)
	return hit and hit.Material==Enum.Material.Water and math.abs(hit.Position.Y)<1.8
end
local function aim(rod,origin,time)
	rod.power=F.power(time-rod.start)
	local camera=workspace.CurrentCamera.CFrame
	local target=F.target(origin,camera.LookVector,rod.distance,rod.power,camera.Position)
	if not target then
		rod.signal.Enabled=false
		rod.ring.Transparency=1
		for _,dot in rod.dots do dot.Transparency=1 end
		return origin+V(0,0,-1)
	end
	-- Throttle the multi-ray clearance test, not the animation.
	if time>=rod.nextCheck then
		rod.nextCheck=time+.045
		chart.FilterDescendantsInstances={workspace.Terrain,workspace:FindFirstChild("Isles")}
		local hit=workspace:Raycast(target+up*10,-up*14,chart)
		rod.surface=hit and hit.Position.Y or 0
		local key=F.waterZone(target,water)
		local area=C.zones[key]
		rod.valid=key and F.clearArc(origin,target,rod.power,chart)
			and area and area.level<=rod.level and (area.level<C.levelIsland or rod.island)
	end
	local color=rod.valid and seafoam or coral
	rod.ring.Color=color
	rod.ring.Transparency=.34
	rod.ring.CFrame=cf(target+up*(rod.surface+.14))*rot(0,0,math.pi/2)
	rod.signal.Enabled=true
	rod.label.Text=rod.valid and "▼" or "×"
	rod.label.TextColor3=color
	for i,dot in rod.dots do
		dot.Position=F.arc(origin+up*2,target,rod.power,i/14)
		dot.Color=color
		dot.Transparency=.28+.25*math.sin(time*10-i)
	end
	return target
end

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local function smooth(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end

-- A small anonymous silhouette dives away. No species is disclosed on a miss.
local function escape(pos)
	local fish=Visual.fish({species=1},true)
	fish:ScaleTo(.7)
	fish.Parent=workspace
	local start=os.clock()
	local offset=workspace.CurrentCamera.CFrame.RightVector*4.8
	local conn
	conn=RunService.PreRender:Connect(function()
		local t=math.min(1,(os.clock()-start)/.66)
		local center=pos+offset*t+up*(7*t*(1-t)-.64)
		fish:PivotTo(CFrame.lookAt(center,center-workspace.CurrentCamera.CFrame.LookVector)*rot(0,0,1.46*t-.73))
		if t>=1 then
			conn:Disconnect()
			fish:Destroy()
			splash(pos+offset,seafoam,.63)
		end
	end)
end

function Visual.line(p,kind,data)
	if not p then return end
	local now=workspace:GetServerTimeNow()
	if kind=="cast" then
		local rod=rig(p)
		clearGuide(rod)
		rod.phase="cast"
		rod.start=math.max(data.start,now-.04)
		rod.flight=data.flight
		rod.pos=data.pos
		rod.power=data.power
		rod.launch=nil
		rod.landed=false
		rod.returnFrom=nil
		rod.fromLift=rod.lift
		rod.fromArm=rod.arm
		rod.fromBend=rod.bend
		rod.fromReach=rod.reach
		if p==owner then sound(workspace.CurrentCamera,"action_swim.mp3",1.8,.19) end
		return
	end
	local rod=rods[p]
	if not rod or rod.phase=="carry" then return end
	if rod.phase=="charge" or rod.phase=="release" then
		clearGuide(rod)
		rod.phase="carry"
		return
	end
	rod.phase=kind
	rod.start=now
	rod.signal.Enabled=kind=="bite" and p==owner
	if kind=="bite" then
		rod.rarity=data.rarity
		rod.line.Width0=.085+rod.rarity*.008
		rod.line.Width1=.06
		rod.label.TextColor3=rod.rarity>=5 and rgb(255,160,254) or gold
		splash(rod.pos,rod.label.TextColor3,1.4)
		sound(rod.float,"impact_water.mp3",1.7,.26)
		sound(p==owner and workspace.CurrentCamera or rod.float,"volume_slider.ogg",1.65)
	else
		rod.returnFrom=rod.float.Position
		rod.ring.Transparency=1
		rod.perfect=data.grade=="Perfect"
		if kind=="lost" then
			escape(rod.pos)
			sound(rod.float,"impact_water.mp3",.73,.31)
		elseif rod.perfect then
			splash(rod.pos,gold,3.4)
			sound(p==owner and workspace.CurrentCamera or rod.float,"volume_slider.ogg",1.97,.64)
		end
	end
end

-- The target moves relative to the torso. The rod is always drawn from the
-- actual animated hand, including when IK is unavailable on an R6 avatar.
local function reach(rod,root,hand,h)
	if not rod.ik then
		local upper=rod.char:FindFirstChild("RightUpperArm")
		if not upper or hand.Name~="RightHand" then return end
		rod.goal=node(root)
		rod.pole=node(root)
		rod.pole.Position=V(2.9,-.6,.8)
		local ik=Instance.new("IKControl")
		ik.Name="AnglerGrip"
		ik.Type=Enum.IKControlType.Position
		ik.EndEffector=hand
		ik.ChainRoot=upper
		ik.Target=rod.goal
		ik.Pole=rod.pole
		ik.SmoothTime=.043
		ik.Parent=h
		rod.ik=ik
	end
	rod.goal.Position=V(1.23+rod.arm*.18,-.46+rod.arm*1.64,-.98-rod.reach*.84+rod.arm*.53)
	rod.ik.Weight=rod.phase=="carry" and .65 or .98
end

local function update(rod,root,hand,h,time,dt)
	local age=time-rod.start
	local phase=rod.phase
	local returning=rod.returnFrom~=nil
	local duration=phase=="lost" and .75 or phase=="landed" and .72 or .42
	if returning and age>=duration or phase=="release" and age>.42 then
		rod.returnFrom=nil
		returning=false
		phase="carry"
		rod.phase=phase
		rod.line.Width0=rod.aurora and .085 or .048
		rod.line.Width1=.032
	end

	local idle=phase=="carry"
	local hooked=phase=="bite"
	local destination=rod.pos
	local look=root.CFrame.LookVector
	local rest=look+root.CFrame.RightVector*.26
	local lift,bend,arm,extension=.89+.024*math.sin(time*2.1),.07,0,0
	local rate=13
	if phase=="charge" then
		destination=aim(rod,root.Position,time)
		rod.pos=destination
		lift=1.48+rod.power*.69
		bend=-.31*rod.power
		arm=.54+rod.power*.46
	elseif phase=="release" then
		lift,bend,arm=rod.lift,rod.bend,rod.arm
	elseif phase=="cast" then
		local wind=smooth(age/.065)
		local swing=smooth((age-.045)/.155)
		local settle=smooth((age-.2)/.35)
		local function castPose(from,back,forward,resting)
			local loaded=from+(back-from)*wind
			return loaded+(forward-loaded)*swing+(resting-forward)*settle
		end
		lift=castPose(rod.fromLift,1.48+rod.power*.69,.51,.91)
		arm=castPose(rod.fromArm,.54+rod.power*.46,.12,.2)
		extension=castPose(rod.fromReach,0,1,.48)
		bend=castPose(rod.fromBend,-.29,.24,.23)-.51*math.sin(swing*math.pi)
		if age>.2 then bend+=.21*math.sin((age-.2)*23)*math.exp(-9*(age-.2)) end
		rate=math.huge
	elseif hooked then
		local strain=rod.rarity*.064
		lift=1.28+.18*math.exp(-age*4)
		bend=1.01+strain+(.09+strain*.3)*math.sin(age*(13+rod.rarity))
		arm=.57
		extension=.35
		rate=24
	elseif returning then
		local pull=math.sin(math.min(1,age/duration)*math.pi)
		if phase=="landed" then
			lift=1.08+pull*.87
			bend=(rod.perfect and 1.87 or 1.18)*(1-smooth((age-.13)/.38))
			arm=.87*pull
			rate=28
		else
			lift+=pull*.46
			arm=pull*.52
			bend-=.22*pull
		end
	end
	local alpha=rate==math.huge and 1 or 1-math.exp(-dt*rate)
	rod.lift+=(lift-rod.lift)*alpha
	rod.arm+=(arm-rod.arm)*alpha
	rod.reach+=(extension-rod.reach)*alpha
	rod.bend+=(bend-rod.bend)*alpha
	reach(rod,root,hand,h)

	local grip=hand.Name=="RightHand" and hand.Position or hand.CFrame*V(0,-hand.Size.Y*.4,0)
	local delta=(not idle and destination) and destination-grip or rest
	local flat=V(delta.X,0,delta.Z)
	local dir=flat.Magnitude>.001 and flat.Unit or -Vector3.zAxis
	if rod.dir then
		local turn=math.atan2(rod.dir:Cross(dir).Y,rod.dir:Dot(dir))
		dir=rot(0,turn*(1-math.exp(-dt*19)),0)*rod.dir
	end
	rod.dir=dir
	local tip=grip
	local side=dir:Cross(up)
	for n,bar in rod.segments do
		local angle=rod.lift-rod.bend*(n/7)^1.4
		local point=tip+(dir*math.cos(angle)+up*math.sin(angle))*.95
		bar.CFrame=CFrame.lookAt((tip+point)/2,point,side)
		if n==1 then
			rod.spool.CFrame=bar.CFrame*cf(.16,0,0)
			rod.handle.CFrame=bar.CFrame*cf(0,0,.72)
		end
		tip=point
	end
	local hanging=tip-up*1.25+side*(math.sin(time*3)*.12)
	if returning then
		local u=smooth(age/duration)
		positionFloat(rod,rod.returnFrom:Lerp(hanging,u)+up*(11*u*(1-u)))
	elseif hooked or (phase=="cast" and age>=rod.flight) then
		if not rod.landed then
			rod.landed=true
			splash(rod.pos,white,.8+rod.power*.7)
			sound(rod.float,"impact_water.mp3",1.5)
		end
		local bob=hooked and .1-.37*math.sin(age*18) or .29+math.sin(age*3)*.085
		positionFloat(rod,rod.pos+up*bob+side*.07*math.sin(age*2))
		local t=(age*(hooked and 2.7 or .8))%1
		rod.ring.Size=V(.032,1+t*2,1+t*2)
		rod.ring.CFrame=cf(rod.pos+up*.14)*rot(0,0,math.pi/2)
		rod.ring.Transparency=.54+.46*t
	elseif phase=="cast" and age>=.2 then
		if not rod.launch then
			rod.launch=root.Position+up*2
			rod.follow=rod.float.Position-rod.launch
		end
		local u=math.clamp((age-.2)/(rod.flight-.2),0,1)
		-- Ease from the trailing float into the same arc used for clearance.
		local travel=F.arc(rod.launch,rod.pos,rod.power,u)
		positionFloat(rod,travel+rod.follow*(1-smooth(u/.46)))
	else
		local drag=phase=="cast" and -dir*(3.9*smooth(age/.2)) or Vector3.zero
		positionFloat(rod,hanging+drag)
	end
	rod.tip.WorldAxis=-up
	rod.line.Attachment1.WorldAxis=up
	local slack=phase=="cast" and math.min(2,flat.Magnitude*.038) or phase=="lost" and 1.2*(1-age/duration) or 0
	rod.line.CurveSize0=slack
	rod.line.CurveSize1=slack
end

Players.PlayerRemoving:Connect(remove)
local nextScan=0
RunService.PreRender:Connect(function(dt)
	local time=workspace:GetServerTimeNow()
	local camera=workspace.CurrentCamera
	if not camera then return end
	-- Only nearby avatars need a rendered carry pose.
	if time>=nextScan then
		nextScan=time+.45
		for _,p in Players:GetPlayers() do
			local char=p.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local tier=p:GetAttribute("Rod")
			local rod=rods[p]
			local near=root and (p==owner or (camera.CFrame.Position-root.Position).Magnitude<150)
			if rod and (char~=rod.char or (rod.phase=="carry" and
				(not near or tier~=rod.tier or rod.aurora~=p:GetAttribute("Aurora")))) then remove(p) end
			if near and tier and not rods[p] then rig(p) end
		end
	end
	for p,rod in rods do
		local char=p.Character
		local hand=char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		local root=char and char:FindFirstChild("HumanoidRootPart")
		local h=char and char:FindFirstChildOfClass("Humanoid")
		if not hand or not root or not h or h.Health<=0 or char~=rod.char then
			remove(p)
		else
			update(rod,root,hand,h,time,dt)
		end
	end
end)

local function catchSound(root,rarity)
	-- Layer short, local sound effects so remote anglers also hear the catch.
	if rarity>=6 then
		sound(root,"impact_water.mp3",.64)
		sound(root,"volume_slider.ogg",.86)
		task.delay(.17,function()
			if root.Parent then sound(root,"volume_slider.ogg",1.96) end
		end)
	elseif rarity==5 then
		sound(root,"impact_water.mp3",.82)
		sound(root,"volume_slider.ogg",1.76)
	elseif rarity>=3 then
		sound(root,"volume_slider.ogg",1.48)
	else
		sound(root,"volume_slider.ogg",1.13,.37)
	end
end

function Visual.reveal(p,f,pos)
	if not p then return end
	local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local m=Visual.fish(f)
	local species=C.fish[f.species]
	local myth=species.rarity>=6
	local tint=C.tint[f.mutation] or species.color
	m:ScaleTo(myth and 2.2 or .75+species.rarity*.11)
	m.Parent=workspace
	local start=os.clock()
	sound(root,"impact_water.mp3",.96)
	splash(pos,tint,myth and 4 or 1.2+species.rarity*.35)
	local conn
	conn=game:GetService("RunService").RenderStepped:Connect(function()
		local t=(os.clock()-start)/1.58
		if t>=1 or not root.Parent then conn:Disconnect() m:Destroy() return end
		local u=math.min(t*2.25,1)
		local target=root.Position+up*(myth and 5.5 or 4.3)
		local center=pos:Lerp(target,u)+up*(u*(1-u)*20+math.sin(t*11)*.26)
		local facing=CFrame.lookAt(center,center+workspace.CurrentCamera.CFrame.LookVector)
		m:PivotTo(facing*rot(0,(1-u)*math.pi+.2*math.sin(t*9),.25*math.sin(t*14)))
		if u==1 and not m:GetAttribute("Shown") then
			m:SetAttribute("Shown",true)
			burst(target,tint,myth and 220 or f.grade=="Perfect" and 84 or 40)
			catchSound(root,species.rarity)
		end
	end)
end
return Visual
