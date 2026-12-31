-- One server clock and one active cast per equipped player.
local Players = game:GetService("Players")
local angling = game:GetService("ReplicatedStorage"):WaitForChild("Angling")
local action = angling:WaitForChild("Action")
local timing = require(angling:WaitForChild("Timing"))
local sessions = {}
local random = Random.new()
local up = Vector3.yAxis

local function landing(s, look, power)
	if typeof(look) ~= "Vector3" or not (math.abs(look.Magnitude - 1) < .01) then return end
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < .02 then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {s.player.Character}
	local start = s.origin + up * 1.5
	local endpoint = start + flat.Unit * timing.distance(power)
	local hit = workspace:Raycast(endpoint, -up * 19, params)
	if not hit or hit.Instance ~= workspace.Terrain or hit.Material ~= Enum.Material.Water then return end
	-- No snap-to-water search. Reject an obstructed arc to this exact point.
	params.IgnoreWater = true
	local prev = start
	for i = 1, 8 do
		local t = i/8
		local pt = start:Lerp(hit.Position, t) + up * (4*timing.BobberArcHeight*t*(1-t))
		if workspace:Raycast(prev, pt-prev, params) then return end
		prev = pt
	end
	return hit.Position
end

local function enter(s, state, duration, detail)
	local now = workspace:GetServerTimeNow()
	s.state, s.start, s.deadline = state, now, duration and now + duration
	if state == "TestCatchResult" then
		action:FireClient(s.player, s.player, state, now)
	else
		action:FireAllClients(s.player, state, now, s.target, detail)
	end
end

local function session(p)
	local c = p.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local rod = root and h and h.Health > 0 and c:FindFirstChild("StarterSpaceRod")
	local s = sessions[p]
	if s and (s.rod ~= rod or s.root ~= root) then
		s.rod:SetAttribute("PerfectCast", nil)
		enter(s, "Idle")
		sessions[p], s = nil, nil
	end
	if not s and rod and rod:IsA("Tool") and rod:FindFirstChild("Handle") then
		s = {player=p, rod=rod, root=root}
		sessions[p] = s
		enter(s, "RodEquipped")
	end
	return s
end

local function retrieve(s, reason)
	s.success = reason == "Success"
	enter(s, "ReelingBack", timing.retrieve, reason)
end

local function advance(s, now)
	local state = s.state
	if s.origin and state ~= "ReelingBack" and (s.root.Position-s.origin).Magnitude > 10 then
		retrieve(s, "Cancel")
		return
	end
	if not s.deadline or now < s.deadline then return end
	if state == "Casting" then
		if s.target then
			enter(s, "WaitingForBite", random:NextNumber(5,12))
		else
			retrieve(s, "Invalid")
		end
	elseif state == "WaitingForBite" then
		enter(s, "BiteTriggered", timing.bite)
	elseif state == "ReelingBack" then
		s.origin, s.target, s.quality = nil, nil, nil
		s.rod:SetAttribute("PerfectCast", nil)
		if s.success then enter(s, "TestCatchResult", timing.result)
		else enter(s, "ReturnToIdle", .1) end
	elseif state == "TestCatchResult" then
		enter(s, "ReturnToIdle", .1)
	elseif state == "ReturnToIdle" then
		enter(s, "RodEquipped")
	else
		retrieve(s, "Escape")
	end
end

action.OnServerEvent:Connect(function(player, command, arg)
	local s = session(player)
	if not s then return end
	local now = workspace:GetServerTimeNow()
	advance(s, now)
	local state = s.state
	if command == "Charge" and state == "RodEquipped" then
		enter(s, "ChargingCast")
	elseif command == "Cast" and state == "ChargingCast" then
		local power = timing.charge(now-s.start)
		s.origin = s.root.Position
		s.target = landing(s, arg, power)
		local perfect = s.target ~= nil and timing.perfect(power)
		s.rod:SetAttribute("PerfectCast", perfect)
		s.quality = perfect and 1.03 or 1
		enter(s, "Casting", s.target and timing.flight or .42, not s.target and "Invalid" or perfect and "Perfect" or nil)
	elseif command == "Cancel" and (state == "ChargingCast" or state == "Casting" or state == "WaitingForBite") then
		retrieve(s, "Cancel")
	elseif command == "Hook" and state == "BiteTriggered" then
		enter(s, "ReelMinigame", 20)
	elseif command == "Strike" and (state == "ReelMinigame" or state == "RetryMinigame") then
		local allowance = math.clamp(player:GetNetworkPing()*1.5 + .05, .08, .30)
		if type(arg) ~= "number" or not (arg >= s.start and arg <= now+.1) then return end
		local retry = state == "RetryMinigame"
		-- Count a delayed click exactly once, limiting compensation to measured latency.
		local x, half = timing.hook(math.clamp(arg,now-allowance,now)-s.start, retry)
		if math.abs(x) <= half then retrieve(s, "Success")
		elseif retry then retrieve(s, "Miss")
		else enter(s, "RetryMinigame", 20) end
	end
end)

Players.PlayerRemoving:Connect(function(p) sessions[p] = nil end)
game:GetService("RunService").Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	for _,p in Players:GetPlayers() do
		local s = session(p)
		if s then advance(s, now) end
	end
end)
