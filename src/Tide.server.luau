local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Studio = game:GetService("RunService"):IsStudio()
local Developers = {} -- Add approved numeric UserIds as [12345] = true.
local C = require(RS.Catalog)
local F = require(RS.Fishing)
local E = require(script.Parent.Economy)
local World = require(script.Parent.World)
local Profiles = require(script.Parent.Profiles)
local sessions, loading = {}, {}
local weather = "Clear"
local untilTime = os.time()+180
local random = Random.new()
local remote = Instance.new("RemoteEvent")
remote.Name = "Tide"
local function now() return workspace:GetServerTimeNow() end
local function dev(p) return Studio or Developers[p.UserId] == true end
local function toast(p,msg)
	if msg and msg ~= "" then remote:FireClient(p,"toast",msg) end
end
local function root(p)
	local char = p.Character
	local h = char and char:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then return char:FindFirstChild("HumanoidRootPart") end
end
local function zone(p)
	local r = root(p)
	return r and World.near(r.Position) or "Shore"
end
local function sync(p,s)
	local biggest = 0
	for _,entry in s.d.book do biggest = math.max(biggest,entry.weight) end
	p.leaderstats["Biggest kg"].Value = biggest
	p:SetAttribute("Rod",s.d.rod)
	p:SetAttribute("Aurora",s.d.aurora==true)
	s.zone = s.cast and s.cast.zone or zone(p)
	remote:FireClient(p,"update",s.d,s.zone,weather,dev(p))
end
local function idle(p)
	remote:FireClient(p,"phase","idle",{})
end
local function stop(p,s,msg,outcome,grade,marker)
	s.cast = nil
	if outcome then
		local result={duration=outcome=="lost" and 1 or 1.6,grade=grade or "Miss",marker=marker or 1}
		s.recovering=true
		remote:FireAllClients("line",p,outcome,result)
		remote:FireClient(p,"phase",outcome,result)
		task.delay(result.duration,function()
			s.recovering=nil
			if not s.leaving then idle(p) end
		end)
	else
		remote:FireAllClients("line",p,"cancel",{})
		idle(p)
	end
	toast(p,msg)
end
local function close(p)
	local s = sessions[p]
	if not s or s.leaving then return end
	s.leaving = true
	World.removeBoat(p)
	Profiles.save(p,s,true)
	sessions[p] = nil
end
local function join(p)
	if loading[p] or sessions[p] then return end
	p.CameraMaxZoomDistance=32
	loading[p] = true
	local s = Profiles.load(p)
	loading[p] = nil
	if not s then p:Kick("Your fishing log is unavailable or still open. Please rejoin shortly.") return end
	sessions[p] = s
	if not p.Parent then close(p) return end
	local board = Instance.new("Folder")
	board.Name = "leaderstats"
	local weight = Instance.new("NumberValue")
	weight.Name = "Biggest kg"
	weight.Parent = board
	board.Parent = p
	sync(p,s)
	p.CharacterRemoving:Connect(function()
		if s.cast then stop(p,s) end
	end)
	while sessions[p] == s and not s.leaving do
		task.wait(55)
		if sessions[p] == s and not Profiles.save(p,s,false) then toast(p,"Save delayed • retrying automatically") end
	end
end
local function event(name)
	weather = name
	untilTime = os.time() + (name=="Clear" and 200 or 100)
	remote:FireAllClients("weather",name)
end
local function integer(v)
	return type(v)=="number" and v>=0 and v<=10000000 and v%1==0
end
local function admin(p,s,a,b)
	if not dev(p) or type(a)~="string" then return end
	if a=="reset" then
		World.removeBoat(p)
		s.d=E.new()
		return "Test data reset"
	elseif a=="teleport" and type(b)=="string" and C.zones[b] then World.teleport(p,b)
	elseif a=="event" and type(b)=="string" and table.find(C.events,b) then event(b)
	elseif a=="island" then return E.dev(s.d,a,b)
	elseif a=="fish" and type(b)=="table" and integer(b.species) and C.fish[b.species] then
		if b.weight~=nil and not (type(b.weight)=="number" and b.weight>0 and b.weight<=1e6) then return "Check weight" end
		if b.trait and not table.find(C.traits,b.trait) then return "Check trait" end
		if b.mutation and not table.find(C.mutations,b.mutation) then return "Check mutation" end
		return E.dev(s.d,a,{species=b.species,weight=b.weight,trait=b.trait,mutation=b.mutation})
	elseif integer(b) and (table.find({"coins","pearls","xp","level"},a)
		or (a=="complete" and C.fish[b]) or (table.find({"rod","hook","sinker","cooler","boat"},a) and C[a][b])) then
		return E.dev(s.d,a,b)
	end
end

local function supported(p,r)
	if not r or not (r.Position.Y>=-4 and r.Position.Y<=22 and r.Position.Magnitude<1400) then return false end
	local params=RaycastParams.new()
	params.FilterDescendantsInstances={p.Character}
	params.RespectCanCollide=true
	return workspace:Raycast(r.Position+Vector3.yAxis*2,-Vector3.yAxis*10,params)~=nil
end
local function charge(p,s)
	if s.cast or s.recovering then return end
	local r=root(p)
	if not supported(p,r) then idle(p) toast(p,"Stand near water to cast.") return end
	if #s.d.bag>=C.cooler[s.d.cooler].capacity then
		idle(p)
		remote:FireClient(p,"open","bag")
		return
	end
	s.cast={phase="charge",start=now(),origin=r.Position}
end
local function inRange(r,c)
	return r and (r.Position-c.pos).Magnitude<=c.stats.distance+8
end
local function cast(p,s,aim,power,camera)
	local c=s.cast
	if not c then
		if not s.recovering then idle(p) end
		return
	end
	if c.phase~="charge" then return end
	local r,d=root(p),s.d
	local held=now()-c.start
	if not supported(p,r) or held>12 or (r.Position-c.origin).Magnitude>35 then
		stop(p,s,"Steady your footing and cast again.") return
	end
	if not C.rod[d.rod] or not d.owned.rod[tostring(d.rod)] then
		stop(p,s,"Equip a rod first.") return
	end
	if typeof(camera)~="Vector3" or not ((camera-r.Position).Magnitude<=40)
		or typeof(aim)~="Vector3" or not (math.abs(aim.Magnitude-1)<.01)
		or type(power)~="number" or not (power>=.2 and power<=1) then
		stop(p,s,"Aim over the water and release.") return
	end
	power=math.min(power,F.power(held+.1))
	local stats=C.stats(d)
	local pos=World.target(r.Position,aim,stats.distance,power,camera)
	local key=pos and World.zone(pos)
	if not key then stop(p,s,"Aim at open water • try a different distance.") return end
	local info=C.zones[key]
	if info.level>d.level then stop(p,s,info.name.." opens at level "..info.level) return end
	if info.level>=C.levelIsland and not d.island then stop(p,s,"Buy a Crownwater pass at the dock first.") return end
	local distance=Vector3.new(pos.X-r.Position.X,0,pos.Z-r.Position.Z).Magnitude
	if not (distance<=stats.distance*power+.01) then stop(p,s,"Aim closer to shore.") return end
	-- A full charge aimed at shallow water still uses the short-range fish pool.
	local reach=math.min(power,(distance+.0001)/stats.distance)
	local selected=E.select(d,key,weather,reach)
	if #selected==0 then stop(p,s,"Try a stronger rod or a different fishing spot.") return end

	c.phase="wait"
	c.pos,c.zone,c.reach,c.stats=pos,key,reach,stats
	c.pending,c.weather,c.rarity=selected,weather,C.fish[selected[1]].rarity
	local start,flight=now(),F.flight(power)
	remote:FireAllClients("line",p,"cast",{start=start,flight=flight,pos=pos,power=power})
	remote:FireClient(p,"phase","wait",{start=start,flight=flight,power=power,zone=key,distance=distance})
	task.delay(flight+F.waitTime(c.rarity,stats,random:NextNumber()),function()
		if s.cast~=c or s.leaving then return end
		if not inRange(root(p),c) then stop(p,s,"Stay closer to your bobber.") return end
		s.lastTime=now()
		c.phase="bite"
		c.prompt=F.challenge(c.rarity,stats)
		c.prompt.start=now()
		remote:FireClient(p,"phase","bite",c.prompt)
		remote:FireAllClients("line",p,"bite",c.prompt)
	end)
end
local function land(p,s,c,grade,marker)
	local r=root(p)
	if not inRange(r,c) or World.zone(c.pos)~=c.zone then
		stop(p,s,"The line slipped free.","lost","Miss",marker) return
	end
	local group,chorus=false,s.d.sinker==3
	for other,friend in sessions do
		local near=root(other)
		if other~=p and near and (near.Position-r.Position).Magnitude<=45 and friend.lastTime and now()-friend.lastTime<25 then
			group=true
			chorus=chorus or friend.d.sinker==3
		end
	end
	local oldLevel,oldCount=s.d.level,s.d.discovered
	local catches=E.roll(s.d,c.zone,c.weather,group,group and chorus,c.reach,c.pending,grade)
	if #catches==0 then stop(p,s,"No room in your cooler.","lost","Miss",marker) return end
	stop(p,s,nil,"landed",grade,marker)
	sync(p,s)
	remote:FireClient(p,"catch",catches)
	remote:FireAllClients("reveal",p,catches[1],c.pos)
	for _,fish in catches do
		local species=C.fish[fish.species]
		if species.rarity>=5 then
			remote:FireAllClients("toast",p.DisplayName.." landed "..species.name.." • "..fish.weight.." kg!")
		end
	end
	if s.d.discovered//5>oldCount//5 then
		remote:FireAllClients("toast",p.DisplayName.." logged "..s.d.discovered.." species!")
	end
	if oldLevel<s.d.level then toast(p,"Level "..s.d.level.."  •  "..C.nextUnlock(s.d.level)) end
end

local function reel(p,s)
	local c=s.cast
	if not c then return end
	local clock=now()
	if c.phase=="wait" then
		if clock>=(c.warning or 0) then
			toast(p,"No bite yet • watch the float.")
			c.warning=clock+1.4
		end
		return
	end
	if c.phase~="bite" then return end
	-- The first press consumes the opportunity, even if it misses.
	c.phase="resolved"
	local q=c.prompt
	local elapsed=clock-q.start-math.clamp(p:GetNetworkPing(),0,.18)
	local marker=F.marker(q,elapsed)
	local grade=F.grade(q,elapsed)
	if grade=="Miss" then
		stop(p,s,nil,"lost",grade,marker)
	else
		land(p,s,c,grade,marker)
	end
end

remote.OnServerEvent:Connect(function(p,action,a,b,camera)
	local s=sessions[p]
	if not s or s.leaving or s.closing or type(action)~="string" then return end
	local clock=now()
	s.tokens=math.min(12,(s.tokens or 12)+(clock-(s.tick or clock))*6)
	s.tick=clock
	if s.tokens<1 then return end
	s.tokens-=1
	if action=="ready" then
		if s.ready then return end
		s.ready=true
		sync(p,s)
		if s.temporary then toast(p,"Studio preview • progress lasts this session") end
		return
	elseif action=="charge" then charge(p,s) return
	elseif action=="cast" then cast(p,s,a,b,camera) return
	elseif action=="cancel" then
		if s.cast and (s.cast.phase=="charge" or s.cast.phase=="wait") then stop(p,s,"Line pulled back.") end
		return
	elseif action=="reel" then reel(p,s) return
	elseif s.cast then toast(p,"Finish your cast first.") return end
	local msg
	if action=="dev" and dev(p) then msg=admin(p,s,a,b)
	elseif action=="aurora" then
		local d=s.d
		if not d.hasAurora then
			if d.pearls<5 then toast(p,"Collect 5 Pearls to unlock Aurora.") return end
			d.pearls-=5
			d.hasAurora=true
		end
		d.aurora=not d.aurora
		msg=d.aurora and "Aurora finish equipped" or "Classic finish equipped"
	elseif action=="spawn" and s.d.boat>0 then
		if clock<(s.nextBoat or 0) then return end
		s.nextBoat=clock+3
		local spec=table.clone(C.boat[s.d.boat])
		spec.aurora=s.d.aurora
		msg=World.spawnBoat(p,spec)
	elseif action=="buy" and table.find({"rod","hook","sinker","cooler","boat","island"},a) and integer(b) and b>0 then
		if a~="island" and not C[a][b] then return end
		msg=E.action(s.d,action,a,b)
	elseif table.find({"favorite","sell","discard"},action) and (integer(a) or a=="all" and action~="favorite") then
		msg=E.action(s.d,action,a)
	else return end
	sync(p,s)
	toast(p,msg)
end)

World.build()
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt,p)
	local menu=prompt:GetAttribute("Menu")
	if menu and sessions[p] and not sessions[p].cast then remote:FireClient(p,"open",menu) end
end)
Players.PlayerRemoving:Connect(close)
Players.PlayerAdded:Connect(join)
for _,p in Players:GetPlayers() do task.spawn(join,p) end
game:BindToClose(function()
	for p in sessions do task.spawn(close,p) end
	while next(sessions) or next(loading) do task.wait(.1) end
end)
remote.Parent=RS
while task.wait(.35) do
	if os.time()>=untilTime then
		event(weather=="Clear" and (random:NextNumber()<.6 and "Rainstorm" or "Eclipse") or "Clear")
	end
	for p,s in sessions do
		if s.leaving then continue end
		local c=s.cast
		if c then
			if c.phase=="charge" then
				if now()-c.start>12 then stop(p,s,"Charge released • hold again to cast.") end
			elseif not inRange(root(p),c) then
				stop(p,s,"Line slipped • stay closer to the float.","lost")
			elseif c.phase=="bite" and now()>c.prompt.start+c.prompt.duration+.18 then
				stop(p,s,"It swam away • try again when ready.","lost")
			end
		end
		local key=s.cast and s.cast.zone or zone(p)
		if s.zone~=key then s.zone=key remote:FireClient(p,"zone",key) end
	end
end
