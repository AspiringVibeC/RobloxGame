local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local Lighting=game:GetService("Lighting")
local Tween=game:GetService("TweenService")
local Input=game:GetService("UserInputService")
local F=require(RS:WaitForChild("Fishing"))
local C=require(RS:WaitForChild("Catalog"))
local Visual=require(RS:WaitForChild("Visual"))
local UI=require(RS:WaitForChild("UI"))
local remote=RS:WaitForChild("Tide")
local helm=RS:WaitForChild("Helm")
local area,weather,mode="Shore",nil,"idle"
local profile,chargeStart,launchTime
local function send(...)
	remote:FireServer(...)
end
local ui=UI.start(send,Visual.preview)
local filter=Instance.new("ColorCorrectionEffect")
filter.Parent=Lighting
local depth=Instance.new("ColorCorrectionEffect")
depth.Parent=Lighting
local function setArea(key)
	if key==area then return end
	area=key
	local lake=key=="Basin" or key=="Deep" or key=="Grotto"
	Tween:Create(depth,TweenInfo.new(1.4),{
		TintColor=lake and Color3.fromRGB(186,216,255) or Color3.new(1,1,1),
		Brightness=key=="Grotto" and -.13 or lake and -.05 or 0,
		Contrast=lake and .09 or 0,
	}):Play()
end
local cloud=Instance.new("Part")
cloud.Name="Local sky"
cloud.Transparency=1
cloud.Size=Vector3.new(64,1,64)
cloud.Anchored=true
cloud.CanCollide=false
cloud.CanQuery=false
cloud.CanTouch=false
cloud.Parent=workspace
local rain=Instance.new("ParticleEmitter")
rain.Texture="rbxasset://textures/particles/sparkles_main.dds"
rain.EmissionDirection=Enum.NormalId.Bottom
rain.Color=ColorSequence.new(Color3.fromRGB(153,223,255))
rain.Speed=NumberRange.new(60,70)
rain.Rate=720
rain.Size=NumberSequence.new(.29)
rain.Lifetime=NumberRange.new(.81)
rain.Orientation=Enum.ParticleOrientation.VelocityParallel
rain.Squash=NumberSequence.new(-.86)
rain.Enabled=false
rain.Parent=cloud
local function change(name)
	if name==weather then return end
	weather=name
	local eclipse=name=="Eclipse"
	rain.Enabled=name=="Rainstorm"
	local t=TweenInfo.new(2)
	Tween:Create(filter,t,{TintColor=eclipse and Color3.fromRGB(226,166,255) or rain.Enabled and Color3.fromRGB(167,195,223) or Color3.new(1,1,1)}):Play()
	Tween:Create(Lighting,t,{ClockTime=eclipse and 19.2 or rain.Enabled and 17.6 or 14.8}):Play()
end
-- Keep the float clear of the avatar while leaving camera rotation to the player.
local framing
local function frameRod(active)
	local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not h then return end
	local view=workspace.CurrentCamera.ViewportSize
	local offset=if view.X<view.Y then Vector3.new(2.4,2.8,0) else Vector3.new(4,3,0)
	if framing then framing:Cancel() end
	framing=Tween:Create(h,TweenInfo.new(.28),{CameraOffset=active and offset or Vector3.zero})
	framing:Play()
end
-- A short lens push leaves the normal camera controls and aim untouched.
local lens,baseFov
local function focusBite(active)
	local camera=workspace.CurrentCamera
	if not active and not baseFov then return end
	if lens then lens:Cancel() end
	baseFov=baseFov or camera.FieldOfView
	local target=active and math.max(1,baseFov-4) or baseFov
	lens=Tween:Create(camera,TweenInfo.new(active and .36 or .48,Enum.EasingStyle.Sine),{FieldOfView=target})
	lens:Play()
	if not active then baseFov=nil end
end
remote.OnClientEvent:Connect(function(kind,a,b,c,d)
	if kind=="update" then
		profile=a
		setArea(b)
		change(c)
		ui.update(a,b,c,d)
	elseif kind=="weather" then
		change(a)
		if profile then ui.zone(area,a) ui.toast(a=="Clear" and "The skies have cleared" or a.." • special fish are stirring!") end
	elseif kind=="zone" then
		setArea(a)
		if profile then ui.zone(a,weather) end
	elseif kind=="line" then
		Visual.line(a,b,c)
	elseif kind=="reveal" then Visual.reveal(a,b,c)
	elseif kind=="phase" then
		launchTime=nil
		focusBite(a=="bite")
		if a=="idle" or a=="lost" or a=="landed" then frameRod(false) end
		if chargeStart then
			chargeStart=nil
			Visual.charge(player,nil)
		end
		mode=a
		ui.phase(a,b)
	elseif kind=="toast" then ui.toast(a)
	elseif kind=="open" and profile then ui.open(a)
	elseif kind=="catch" then ui.catch(a) end
end)
local context=Instance.new("InputContext")
context.Name="Angling"
context.Parent=RS
local function action(name,keys,pressed,released)
	local a=Instance.new("InputAction")
	a.Name=name
	a.Type=Enum.InputActionType.Bool
	a.Parent=context
	for _,key in keys do
		local binding=Instance.new("InputBinding")
		if typeof(key)=="Instance" then binding.UIButton=key else binding.KeyCode=key end
		binding.Parent=a
	end
	a.Pressed:Connect(function()
		if profile and not Input:GetFocusedTextBox() then pressed(a) end
	end)
	if released then a.Released:Connect(function() released(a) end) end
end
local held
local function press(source)
	if mode=="landed" or mode=="lost" or mode=="submitted" then return end
	if mode=="idle" and ui.canRecast() then ui.dismiss() end
	if ui.busy() then
		if source.Name=="Rod" then ui.dismiss() end
		return
	end
	if mode=="idle" then
		if #profile.bag>=C.cooler[profile.cooler].capacity then ui.open("bag") return end
		mode="charge"
		frameRod(true)
		held=source
		chargeStart=workspace:GetServerTimeNow()
		send("charge")
		ui.phase(mode,{start=chargeStart})
		Visual.charge(player,chargeStart,C.stats(profile).distance,profile.level,profile.island)
	elseif mode=="wait" then
		ui.toast("No bite yet. Watch the float.")
	elseif mode=="bite" then
		-- Lock before sending so button and pointer events cannot submit twice.
		mode="submitted"
		ui.freeze()
		send("reel")
	end
end
local function release(source)
	if held~=source or not chargeStart then return end
	local power=F.power(workspace:GetServerTimeNow()-chargeStart)
	chargeStart,held=nil,nil
	mode="launch"
	launchTime=os.clock()
	local camera=workspace.CurrentCamera.CFrame
	send("cast",camera.LookVector,power,camera.Position)
	ui.phase(mode,{power=power})
	Visual.charge(player,nil)
end
local function pullBack()
	if mode=="charge" or mode=="wait" then
		if chargeStart then Visual.charge(player,nil) end
		chargeStart,held=nil,nil
		send("cancel")
	end
end
action("Rod",{Enum.KeyCode.F,Enum.KeyCode.ButtonR2,ui.castButton,ui.timingButton},press,release)
action("Mouse",{Enum.KeyCode.MouseLeftButton},function(source)
	-- UI buttons have their own actions, including the touch/hold button.
	local pos=Input:GetMouseLocation()
	for _,obj in player.PlayerGui:GetGuiObjectsAtPosition(pos.X,pos.Y) do
		if obj:IsA("GuiButton") or obj:IsA("ScrollingFrame") then return end
	end
	press(source)
end,release)
action("Retrieve",{Enum.KeyCode.Q,Enum.KeyCode.ButtonB},function()
	if ui.busy() then ui.dismiss() else pullBack() end
end)
action("Status",{Enum.KeyCode.T,Enum.KeyCode.ButtonY},ui.toggleStatus)
Input.WindowFocusReleased:Connect(function()
	if chargeStart then pullBack() end
end)
task.spawn(function()
	local char=player.Character or player.CharacterAdded:Wait()
	local root=char:WaitForChild("HumanoidRootPart")
	task.wait(.2)
	if root.Position.Z< -86 and root.Position.Z> -120 then
		workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,15,-104),Vector3.new(0,7,-130))
	end
end)
repeat send("ready") task.wait(.45) until profile
while task.wait(.1) do
	-- A rate-limited press/release pair may have no server reply.
	if launchTime and os.clock()-launchTime>3 then
		launchTime=nil
		send("cancel")
		mode="idle"
		frameRod(false)
		ui.phase(mode)
		ui.toast("Cast interrupted. Try again.")
	end
	local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local seat=h and h.SeatPart
	if seat and seat:IsA("VehicleSeat") then helm:FireServer(seat.ThrottleFloat,seat.SteerFloat) end
	if rain.Enabled then cloud.Position=workspace.CurrentCamera.CFrame.Position+Vector3.yAxis*25 end
end
