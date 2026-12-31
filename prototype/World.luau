-- Each observer renders the same timeline. No physics or per-frame remote traffic.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Tween = game:GetService("TweenService")
local Timing = require(game.ReplicatedStorage.Angling.Timing)
local Motion = require(script.Parent:WaitForChild("Motion"))
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local Y = Vector3.yAxis
local World, actors = {}, {}

local function ease(x)
	x = math.clamp(x,0,1)
	return x*x*(3-2*x)
end

local function sound(parent,name,volume,speed)
	local s=Instance.new("Sound")
	s.SoundId="rbxasset://sounds/"..name
	s.RollOffMaxDistance=48
	s.RollOffMinDistance=13
	s.Volume=volume
	s.PlaybackSpeed=speed
	s.Parent=parent
	s:Play()
	Debris:AddItem(s,3)
end

local function splash(pos,bite)
	local ring=Instance.new("Part")
	ring.Name="Float wake"
	ring.Anchored=true
	ring.CanCollide,ring.CanTouch,ring.CanQuery=false,false,false
	ring.CastShadow=false
	ring.Color=Color3.fromRGB(184,221,211)
	ring.Material=Enum.Material.SmoothPlastic
	ring.Shape=Enum.PartType.Cylinder
	ring.Size=V(.025,.18,.18)
	ring.Transparency=.53
	ring.CFrame=CF(pos+Y*.095)*rot(0,0,math.pi/2)
	ring.Parent=workspace
	local width=bite and 2.45 or 1.8
	Tween:Create(ring,TweenInfo.new(.52),{Transparency=1,Size=V(.025,width,width)}):Play()
	local drops=Instance.new("ParticleEmitter")
	drops.Texture="rbxasset://textures/particles/smoke_main.dds"
	drops.Color=ColorSequence.new(ring.Color,Color3.new(1,1,1))
	drops.Size=NumberSequence.new(.18,.035)
	drops.Rate=0
	drops.Speed=NumberRange.new(3,bite and 8 or 6)
	drops.SpreadAngle=Vector2.new(57,57)
	drops.Acceleration=-Y*28
	drops.Lifetime=NumberRange.new(.22,.48)
	drops.Parent=ring
	drops:Emit(bite and 13 or 8)
	sound(ring,"impact_water.mp3",bite and .39 or .17,bite and 1.28 or 1.55)
	Debris:AddItem(ring,2)
end

local function alert(eye,owner)
 local cue=Instance.new(owner and "ScreenGui" or "BillboardGui")
 cue.Name="Bite"
 if owner then
  cue.IgnoreGuiInset=true
  cue.DisplayOrder=6
  cue.Parent=Players.LocalPlayer.PlayerGui
 else
  cue.Size=UDim2.fromOffset(26,30)
  cue.StudsOffsetWorldSpace=Y*1.55
  cue.MaxDistance=34
  cue.Parent=eye
 end
 local mark=Instance.new("TextLabel")
 mark.Name="Reaction"
 mark.BackgroundTransparency=1
 mark.Size=owner and UDim2.fromOffset(36,44) or UDim2.fromScale(1,1)
 mark.Text="!"
 mark.Font=Enum.Font.GothamBold
 mark.TextScaled=true
 mark.TextColor3=Color3.fromRGB(255,240,190)
 mark.TextStrokeColor3=Color3.fromRGB(25,37,39)
 mark.TextStrokeTransparency=.08
 mark.Parent=cue
 return cue
end

local function positionCue(cue,pos)
 local cam=workspace.CurrentCamera
 local pt,visible=cam:WorldToViewportPoint(pos+Y*1.55)
 local x=pt.X
 local head=Players.LocalPlayer.Character:FindFirstChild("Head")
 if head then
  local h=cam:WorldToViewportPoint(head.Position)
  local radius=cam.ViewportSize.Y/(math.tan(math.rad(cam.FieldOfView*.5))*math.max(1,h.Z))
  if math.abs(x-h.X)<radius and math.abs(pt.Y-h.Y)<radius*2 then
   x=h.X+(x<h.X and -1 or 1)*(radius+22)
  end
 end
 cue.Enabled=visible
 cue.Reaction.Position=UDim2.fromOffset(x-18,pt.Y-22)
end

-- Evaluate both palms from one rod transform, as in the Tool's idle welds.
local function hold(x,y,z,yaw,pitch)
	return CF(x,y,z)*rot(0,math.rad(yaw),0)*rot(0,0,math.rad(pitch))*CF(.26,0,0)
end
local idle=hold(.53,-.60,-1.125,139,14)
local function arm(shoulder,palm,length)
	local up=(shoulder-palm).Unit
	local back=Vector3.xAxis:Cross(up).Unit
	return CFrame.fromMatrix(palm+up*length,up:Cross(back),up,back)
end

local function setPose(a,pose)
	local right=arm(V(1.38,.58,-.10),pose*V(-.26,0,0),.95)
	a.right.C0=right
	a.left.C0=arm(V(-1.34,.48,-.32),pose*V(1.12,0,0),.98)
	a.grip.C1=pose:ToObjectSpace(right*a.grip.C0)
	a.pose=pose
end

local function bind(a,tool)
	local armR=tool.Parent:FindFirstChild("Right Arm")
	local grip=armR and armR:FindFirstChild("RightGrip")
	local left=tool:FindFirstChild("Left Arm Support")
	local right=tool:FindFirstChild("Right Arm Support")
	local bob=tool:FindFirstChild("Bobber")
	local line=tool:FindFirstChild("FishingLine")
	local span=line and line:FindFirstChild("Span_06")
	if not (left and right and grip and grip.Part1==tool.Handle and bob and bob:FindFirstChild("Eye")
		and span and span.Attachment0 and span.Attachment1 and bob.Eye:FindFirstChild("LineEnd")) then return end
	local float=bob:Clone()
	for _,p in float:GetChildren() do
		local weld=p:FindFirstChild("Mount")
		if weld then weld:Destroy() end
		p.Anchored=true
	end
	float.WorldPivot=float.Eye.CFrame*rot(0,-math.pi/2,0)*CF(0,-.128,0)
	float.Parent=workspace
	float.Eye.LineEnd.WorldAxis=float.WorldPivot.UpVector
	for _,p in bob:GetChildren() do p.LocalTransparencyModifier=1 end
	a.tool,a.left,a.right,a.grip=tool,left,right,grip
	a.float,a.span,a.original=float,span,span.Attachment1
	span.Attachment1=float.Eye.LineEnd
	span.Segments=10
end

function World.remove(player)
	local a=actors[player]
	if not a then return end
	actors[player]=nil
	Motion.reset(a)
	if a.cue then a.cue:Destroy() end
	if a.float then
		a.float:Destroy()
		if a.span.Parent and a.original.Parent then
			a.span.CurveSize1=0
			a.span.Segments=1
			a.span.Attachment1=a.original
		end
		if a.tool:FindFirstChild("Bobber") then
			for _,p in a.tool.Bobber:GetChildren() do p.LocalTransparencyModifier=0 end
		end
		if a.right.Parent and a.left.Parent and a.grip.Parent then setPose(a,idle) end
	end
end

function World.set(player,state,start,target,detail)
	if state=="Idle" or state=="RodEquipped" or state=="ReturnToIdle" or state=="TestCatchResult" then
		World.remove(player)
		return
	end
	local a=actors[player] or {pose=idle}
	actors[player]=a
	if a.cue then a.cue:Destroy() a.cue=nil end
	Motion.transition(a,state,start)
	a.state,a.start,a.target,a.detail=state,start,target or a.target,detail
	a.from,a.effect=a.pose,false
	if state=="ReelingBack" and (a.launch or a.landed) then a.recall=a.pos end
end

local function surface(target,now)
	return target+Y*(.07+.069*math.sin(now*3.1+target.X)+.02*math.sin(now*5.4))
end

local function BobberSplash(a)
	if a.landed then return end
	a.landed=true
	splash(a.target,false)
end

local function animate(a,elapsed,now,owner)
	local state,detail=a.state,a.detail
	setPose(a,Motion.pose(a,elapsed,now))
	local tip=a.span.Attachment0.WorldPosition
	-- Keep the leader short and on the guide side as the blank passes vertical.
	local rod=a.tool.Handle.CFrame
	local tilt=ease((rod.RightVector.Y-.52)/.47)
	local home=tip-Y:Lerp(rod.UpVector,tilt).Unit*.68
	local pos,sag=home,0
	if state=="Casting" and a.target and detail~="Invalid" and elapsed>=Timing.LineLaunch then
		a.launch=a.launch or home
		local u=math.min(1,(elapsed-Timing.LineLaunch)/(Timing.flight-Timing.LineLaunch))
		local arc=4*u*(1-u)
		pos=a.launch:Lerp(surface(a.target,now),u)+Y*(Timing.BobberArcHeight*arc)
		sag=math.min((tip-pos).Magnitude*.28,1.35*arc+.42*u)
		if u==1 then BobberSplash(a) end
	elseif state=="ReelingBack" then
		if a.recall then
			local u=math.min(1,elapsed/Timing.retrieve)
			pos=a.recall:Lerp(home,ease(u))+Y*(.52*math.sin(math.pi*u))
			if detail=="Miss" then sag=.42*math.sin(math.pi*u) end
		end
	elseif a.target and state~="Casting" then
		pos=surface(a.target,now)
		if state=="WaitingForBite" then
			BobberSplash(a)
			sag=.42-.23*ease(elapsed/.42)
		elseif state=="BiteTriggered" then
			pos-=Y*(.36*math.sin(math.pi*math.min(elapsed/.34,1)))
		end
	end
	a.pos=pos
	a.float:PivotTo(CF(pos))
	a.span.CurveSize1=sag
	if not a.effect then
		a.effect=true
		if state=="BiteTriggered" and a.target then
			splash(a.target,true)
			a.cue=alert(a.float.Eye,owner)
		elseif state=="Casting" and detail=="Invalid" and owner then sound(a.tool.Handle,"action_jump_land.mp3",.4,.79)
		elseif state=="ReelingBack" and detail=="Success" and a.target then
			splash(a.target,false)
			if owner then sound(a.tool.Handle,"volume_slider.ogg",.2,1.32) end
		end
	end
	if owner and a.cue then positionCue(a.cue,pos) end
end

function World.update(now,dt)
	for player,a in actors do
		local tool=player.Character and player.Character:FindFirstChild("StarterSpaceRod")
		if not a.tool and tool then bind(a,tool) end
		if a.tool then
			if tool~=a.tool or not a.grip.Parent or not a.right.Parent or not a.left.Parent then
				World.remove(player)
			else
				animate(a,math.max(0,now-a.start),now,player==Players.LocalPlayer)
			end
		end
	end
end
return World
