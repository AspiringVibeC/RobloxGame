-- Fresh local Studio play session, client command bar. No published profiles.
assert(game:GetService("RunService"):IsStudio() and game.PlaceId==0)
local remote=game.ReplicatedStorage.Tide
local grade,nextPress,d,card,bites
local conn=remote.OnClientEvent:Connect(function(kind,key,q)
	if kind=="phase" and key=="bite" then
		bites+=1
		task.wait(nextPress)
		remote:FireServer("reel")
		task.wait(.24)
		remote:FireServer("reel")
	elseif kind=="phase" and (key=="landed" or key=="lost") then
		grade=q.grade
	elseif kind=="update" then d=key
	elseif kind=="catch" then card=key end
end)
remote:FireServer("dev","reset")
task.wait(.4)
for _,scenario in {{"Miss",.55},{"Good",1.99}} do
	grade,nextPress,bites=nil,scenario[2],0
	remote:FireServer("charge")
	task.wait(.5)
	remote:FireServer("cast",Vector3.new(0,-.26,-1).Unit,.5,Vector3.new(0,15,-105))
	for i=1,225 do if grade then break end task.wait(.1) end
	task.wait(1.75)
	assert(grade==scenario[1] and bites==1,tostring(grade))
	if grade=="Miss" then
		remote:FireServer("favorite",999)
		task.wait(.3)
		assert(not card and d.coins==0 and d.xp==0 and d.pearls==0 and #d.bag==0)
	else
		assert(#card==1 and #d.bag==1 and card[1].grade=="Good" and d.discovered==1)
	end
end
conn:Disconnect()
return "Miss and Good passed with duplicate inputs"
