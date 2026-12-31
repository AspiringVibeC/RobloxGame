-- Private fishing HUD. All positions and window widths use the server's timing functions.
local player = game:GetService("Players").LocalPlayer
local Timing = require(game:GetService("ReplicatedStorage"):WaitForChild("Angling"):WaitForChild("Timing"))
local Hud = {}
local rgb, px, uv = Color3.fromRGB, UDim2.fromOffset, Vector2.new
local ink, ivory, sea = rgb(12, 29, 33), rgb(255, 246, 215), rgb(104, 218, 192)
local green, brass = rgb(107, 224, 146), rgb(240, 191, 109)

local gui = Instance.new("ScreenGui")
gui.Name = "AnglingHud"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local function box(parent, name, x, y, w, h, color, radius, class)
	local v = Instance.new(class or "Frame")
	v.Name = name
	v.Position = px(x, y)
	v.Size = px(w, h)
	v.BackgroundColor3 = color or ink
	v.BackgroundTransparency = color and 0 or 1
	v.BorderSizePixel = 0
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = v
	end
	v.Parent = parent
	return v
end

local function outline(parent, color, alpha, width)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = alpha
	stroke.Thickness = width or 1
	stroke.Parent = parent
end

local function label(parent, text, x, y, size, color, font)
	local t = box(parent, text, x, y, 170, size + 5, nil, nil, "TextLabel")
	t.Text = text
	t.TextColor3 = color
	t.TextSize = size
	t.Font = font or Enum.Font.GothamBold
	t.TextXAlignment = Enum.TextXAlignment.Left
	return t
end

local function panel(name, w, h, position, anchor, class)
	local p = box(gui, name, 0, 0, w, h, ink, 10, class)
	p.Visible = false
	p.BackgroundTransparency = .16
	p.AnchorPoint = anchor
	p.Position = position
	outline(p, ivory, .75)
	return p
end

local meter = panel("Cast", 18, 116, UDim2.fromScale(.57,.5), uv(.5,.5))
meter.BackgroundColor3 = rgb(10,26,41)
local rim = meter.UIStroke
rim.Color = sea
local track = box(meter, "Track", 5, 5, 8, 106, rgb(39,65,74), 4)
local fill = box(track, "Charge", 0, 106, 8, 0, rgb(92,183,151), 3)
fill.AnchorPoint = uv(0, 1)
local zone = box(track, "Perfect", -2, 0, 12, 106 * .07, brass, 3)
zone.BackgroundTransparency = .24
local level = box(track, "Level", -3, 106, 14, 2, ivory, 1)

-- WorldToScreenPoint includes the same top inset as the HUD. Project a
-- shoulder-width offset so the meter stays close at different zoom levels.
local function placeMeter()
	local cam, char = workspace.CurrentCamera, player.Character
	local torso = char and char:FindFirstChild("Torso")
	if not (cam and torso) then return end
	local shoulder = torso.Position + Vector3.yAxis*.28
	local center = cam:WorldToScreenPoint(shoulder)
	local outer = cam:WorldToScreenPoint(shoulder + cam.CFrame.RightVector*2.1)
	local x, y = math.max(center.X+46,outer.X+15), center.Y
	local rod = char:FindFirstChild("StarterSpaceRod")
	local tip = rod and rod:FindFirstChild("TipAttachment",true)
	if tip and rod:FindFirstChild("Handle") then
		-- In side views the blank can sweep across the meter. Follow the
		-- projected underside, leaving room for the hanging float at the tip.
		local a = cam:WorldToScreenPoint(rod.Handle.Position)
		local b = cam:WorldToScreenPoint(tip.WorldPosition)
		if b.Z>0 and b.X>a.X and b.X>x-40 then
			local u = math.clamp((x-a.X)/(b.X-a.X),0,1)
			local drop = math.max(0, 74+a.Y+(b.Y-a.Y)*u-y)
			local lead = math.max(0,1-math.abs(x-b.X)/40)
			y += drop*math.clamp((b.X-x+40)/22,0,1) + lead*(outer.X-center.X)*.36
		end
	end
	local size = gui.AbsoluteSize
	meter.Position = px(math.clamp(x,16,math.max(16,size.X-16)),math.clamp(y,65,math.max(65,size.Y-70)))
end

local reel = panel("Reel", 302, 102, UDim2.new(.5, 0, 1, -92), uv(.5,1))
label(reel, "CLICK IN GREEN", 16, 9, 11, ivory)
local pips = {}
for i=1,2 do
	pips[i] = box(reel, "Attempt"..i, 242+i*16, 15, 12, 4, sea, 2)
end
local function bowl(x)
	return 151 + 126*x, 79 - 38*x*x
end
local target = box(reel, "Strike zone", 151, 76, 46, 40, green, 8)
target.AnchorPoint = uv(.5,.5)
target.BackgroundTransparency = .56
outline(target, green, .08)
for i=-21,21 do
	local x, y = bowl(i/21)
	box(reel, "Arc", x-1, y-1, 2, 2, ivory, 1).BackgroundTransparency = .46
end

-- The hook's eye and curved shank move as a single rigid silhouette.
local hook = box(reel, "Hook", 0, 0, 24, 30)
hook.AnchorPoint = uv(.5,.5)
local eye = box(hook, "Eye", 5, 2, 6, 6, ink, 3)
outline(eye, ivory, 0, 2)
local function segment(ax, ay, bx, by)
	local dx, dy = bx-ax, by-ay
	local s = box(hook, "Shank", (ax+bx)/2, (ay+by)/2, math.sqrt(dx*dx+dy*dy)+1.6, 3, ivory, 2)
	s.AnchorPoint = uv(.5,.5)
	s.Rotation = math.deg(math.atan2(dy, dx))
end
segment(8,8,8,21)
segment(8,21,11,25)
segment(11,25,16,25)
segment(16,25,19,21)
segment(19,21,19,15)
segment(19,15,15,19)

local result = panel("Demo", 217, 92, UDim2.new(1,-26,1,-32), uv(1,1), "CanvasGroup")
box(result, "Accent", 12, 15, 3, 62, sea, 2)
label(result, "TEST CATCH", 27, 12, 11, sea)
label(result, "Sample Fish", 26, 30, 23, ivory)
label(result, "Demo Result", 27, 60, 13, rgb(189, 207, 202), Enum.Font.Gotham)

local start, retry
function Hud.update(now)
	if meter.Visible then
		placeMeter()
		local power = Timing.charge(math.max(0, now-start))
		fill.Size = UDim2.fromScale(1, power)
		local perfect = Timing.perfect(power)
		rim.Transparency = perfect and .06 or .43
		zone.BackgroundTransparency = perfect and .04 or .24
		level.Position = UDim2.new(0,-3,1-power,-1)
	elseif reel.Visible then
		local x = Timing.hook(math.max(0, now-start), retry)
		hook.Position = px(bowl(x))
		hook.Rotation = -x*23
	elseif result.Visible then
		local age = now-start
		local opacity = math.clamp(math.min(age/.21,(Timing.result-age)/.32),0,1)
		result.GroupTransparency = 1-opacity
		result.Position = UDim2.new(1,-26,1,-32+12*(1-opacity)^2)
		if age >= Timing.result then result.Visible = false end
	end
end

function Hud.set(state, startTime)
	start = startTime
	retry = state == "RetryMinigame"
	meter.Visible = state == "ChargingCast"
	reel.Visible = state == "ReelMinigame" or retry
	result.Visible = state == "TestCatchResult"
	if reel.Visible then
		local _, half = Timing.hook(0, retry)
		target.Size = px(252*half,40)
		pips[1].BackgroundColor3 = retry and brass or sea
		pips[2].BackgroundTransparency = retry and 0 or .75
	end
	Hud.update(workspace:GetServerTimeNow())
end
return Hud
