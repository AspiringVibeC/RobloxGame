-- Studio Client command bar, fresh local copy only. Exercises an unsaved test session.
assert(game:GetService("RunService"):IsStudio() and game.PlaceId==0)
local RS=game:GetService("ReplicatedStorage")
local player=game.Players.LocalPlayer
local t=RS:WaitForChild("Tide")
local d,card,message,launch,splash,hook,landed,phase,castPower
local presses=0
local camera=Vector3.new(0,15,-105)
local function now() return workspace:GetServerTimeNow() end
local c=t.OnClientEvent:Connect(function(kind,a,b)
	if kind=="phase" then phase=a end
	if kind=="phase" and a=="wait" then splash=b.start+b.flight castPower=b.power end
	if kind=="phase" and a=="bite" then
		assert(b.start-splash>=5.98 and not card)
		hook=b.start
		presses+=1
		task.wait((b.duration+.22)/2)
		t:FireServer("reel")
		t:FireServer("reel") -- duplicate must not award twice
	end
	if kind=="update" then d=a end
	if kind=="catch" then card=a landed=now() end
	if kind=="toast" then message=a end
end)
local function send(...)
	t:FireServer(...)
	task.wait(.28)
end
send("dev","reset")
assert(d and #d.bag==0)
-- No charge, invalid heading and land must each be rejected.
send("cast",-Vector3.zAxis,1,camera)
assert(phase=="idle")
send("charge")
send("cast",Vector3.new(0/0,0,0),.2,camera)
assert(phase=="idle")
send("charge")
send("cast",Vector3.zAxis,.2,camera)
assert(phase=="idle")
t:FireServer("charge")
send("cast",-Vector3.zAxis,1,camera)
assert(phase=="wait" and castPower<.4)
send("reel")
assert(phase=="wait" and not card)
send("cancel")
assert(phase=="idle")
send("favorite",999)
assert(#d.bag==0 and d.coins==0 and d.xp==0 and d.discovered==0)
launch=now()
send("charge")
task.wait(.39)
send("cast",-Vector3.zAxis,.6,camera)
for i=1,280 do if card then break end task.wait(.1) end
assert(card and card[1].value>0,message or "No catch")
assert(presses==1 and card[1].grade=="Perfect" and landed-hook>2 and landed-launch>=12)
task.wait(1.75)
local f=card[1]
assert(#d.bag==1 and d.book[tostring(f.species)].count==1)
send("favorite",f.id)
send("sell","all")
assert(d.bag[1].favorite)
send("favorite",f.id)
send("sell","all")
assert(d.coins==50+f.value and d.discovered==1)
send("dev","level",12)
send("dev","coins",5000)
send("dev","pearls",12)
send("aurora")
assert(d.aurora and d.pearls>=7)
send("buy","rod",4)
send("buy","boat",1)
send("buy","island",1)
assert(d.island and d.rod==4 and d.boat==1)
send("dev","fish",{species=25,weight=150,trait="Rosegill",mutation="Sunfoil"})
assert(d.bag[1].weight==150 and d.bag[1].mutation=="Sunfoil")
send("dev","event","Rainstorm")
send("spawn")
task.wait(.6)
local h=player.Character:FindFirstChildOfClass("Humanoid")
assert(h.SeatPart and h.SeatPart:IsA("VehicleSeat"),message)
local seat=h.SeatPart
local before=seat.Position
for i=1,40 do RS.Helm:FireServer(1,0) task.wait(.03) end
local distance=(seat.Position-before).Magnitude
c:Disconnect()
assert(distance>3,"Boat stalled")
return {fish=f.species,coins=d.coins,boatTravel=distance,catchSeconds=landed-launch,presses=presses,biteToCatch=landed-hook}
